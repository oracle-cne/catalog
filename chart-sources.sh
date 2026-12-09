# Source lookup functions shared by catalog generation and Application Finder.
is_git_chart_repo() {
	[[ "$1" == git://* ]]
}

is_chart_path_in_git_source() {
	CHART_PATH="$1"

	if [ "$GIT_CHARTS_PATH" = "." ]; then
		[ "$CHART_PATH" = "Chart.yaml" ] || [[ "$CHART_PATH" == */Chart.yaml ]]
	else
		[ "$CHART_PATH" = "${GIT_CHARTS_PATH}/Chart.yaml" ] || [[ "$CHART_PATH" == "${GIT_CHARTS_PATH}"/*/Chart.yaml ]]
	fi
}

normalize_git_clone_url() {
	GIT_URL="$1"

	if [[ "$GIT_URL" == *"://"* ]] || [[ "$GIT_URL" =~ ^[^/]+@[^:]+:.+ ]]; then
		printf "%s" "$GIT_URL"
	else
		printf "https://%s" "$GIT_URL"
	fi
}

parse_git_chart_repo() {
	GIT_REPO_SPEC="${1#git://}"
	GIT_REPO_URL="${GIT_REPO_SPEC%:*}"
	GIT_CHARTS_PATH="${GIT_REPO_SPEC##*:}"

	echo "Parsing Git chart source specification ${1}"
	if [ "$GIT_REPO_URL" = "$GIT_REPO_SPEC" ] || [ -z "$GIT_REPO_URL" ] || [ -z "$GIT_CHARTS_PATH" ]; then
		echo "Git chart source must use git://<git url>:<path to charts>"
		exit 1
	fi

	if [[ "$GIT_CHARTS_PATH" == /* ]] || [[ "$GIT_CHARTS_PATH" == ".." ]] || [[ "$GIT_CHARTS_PATH" == ../* ]] || [[ "$GIT_CHARTS_PATH" == */.. ]] || [[ "$GIT_CHARTS_PATH" == */../* ]]; then
		echo "Git chart path '${GIT_CHARTS_PATH}' must be a relative path inside the cloned repository"
		exit 1
	fi
	GIT_CHARTS_PATH="${GIT_CHARTS_PATH%/}"

	GIT_CLONE_URL=$(normalize_git_clone_url "$GIT_REPO_URL")
	echo "Resolved Git clone URL ${GIT_CLONE_URL}"
	echo "Resolved Git chart path ${GIT_CHARTS_PATH}"
}

parse_github_repo() {
	GITHUB_OWNER=""
	GITHUB_REPO=""
	GITHUB_URL="$1"

	if [[ "$GITHUB_URL" =~ ^https?://github\.com/([^/]+)/([^/?#]+)(\.git)?/?$ ]]; then
		GITHUB_OWNER="${BASH_REMATCH[1]}"
		GITHUB_REPO="${BASH_REMATCH[2]}"
	elif [[ "$GITHUB_URL" =~ ^ssh://git@github\.com/([^/]+)/([^/?#]+)(\.git)?/?$ ]]; then
		GITHUB_OWNER="${BASH_REMATCH[1]}"
		GITHUB_REPO="${BASH_REMATCH[2]}"
	elif [[ "$GITHUB_URL" =~ ^git@github\.com:([^/]+)/([^/]+)(\.git)?$ ]]; then
		GITHUB_OWNER="${BASH_REMATCH[1]}"
		GITHUB_REPO="${BASH_REMATCH[2]}"
	elif [[ "$GITHUB_URL" =~ ^github\.com/([^/]+)/([^/?#]+)(\.git)?/?$ ]]; then
		GITHUB_OWNER="${BASH_REMATCH[1]}"
		GITHUB_REPO="${BASH_REMATCH[2]}"
	else
		return 1
	fi

	GITHUB_REPO="${GITHUB_REPO%.git}"
	echo "Resolved GitHub repository ${GITHUB_OWNER}/${GITHUB_REPO}"
}

github_api_url() {
	GITHUB_API_BASE="${GITHUB_API_URL:-https://api.github.com}"
	printf "%s/%s" "${GITHUB_API_BASE%/}" "${1#/}"
}

github_api_get_json() {
	GITHUB_API_PATH="$1"
	shift
	GITHUB_XTRACE_ENABLED=""
	if [[ "$-" == *x* ]]; then
		GITHUB_XTRACE_ENABLED=1
		set +x
	fi
	GITHUB_CURL_ARGS=(
		-L --fail -sS
		-H "Accept: application/vnd.github+json"
		-H "X-GitHub-Api-Version: 2026-03-10"
	)
	if [ -n "${GITHUB_TOKEN:-}" ]; then
		GITHUB_CURL_ARGS+=(-H "Authorization: Bearer ${GITHUB_TOKEN}")
	elif [ -n "${GH_TOKEN:-}" ]; then
		GITHUB_CURL_ARGS+=(-H "Authorization: Bearer ${GH_TOKEN}")
	fi

	GITHUB_RESPONSE=$(curl "${GITHUB_CURL_ARGS[@]}" "$@" "$(github_api_url "$GITHUB_API_PATH")")
	GITHUB_STATUS="$?"
	printf "%s" "$GITHUB_RESPONSE"
	if [ -n "$GITHUB_XTRACE_ENABLED" ]; then
		set -x
	fi
	return "$GITHUB_STATUS"
}
github_blob_content() {
	GITHUB_BLOB_SHA="$1"
	GITHUB_BLOB_RESPONSE=$(github_api_get_json "/repos/${GITHUB_OWNER}/${GITHUB_REPO}/git/blobs/${GITHUB_BLOB_SHA}")
	if [ "$?" != "0" ]; then
		echo "Could not fetch GitHub blob ${GITHUB_BLOB_SHA} from ${GITHUB_OWNER}/${GITHUB_REPO}"
		exit 1
	fi

	GITHUB_BLOB_ENCODING=$(echo "$GITHUB_BLOB_RESPONSE" | yq -p=json -r '.encoding // ""')
	GITHUB_BLOB_DATA=$(echo "$GITHUB_BLOB_RESPONSE" | yq -p=json -r '.content // ""')
	if [ "$GITHUB_BLOB_ENCODING" = "base64" ]; then
		printf "%s" "$GITHUB_BLOB_DATA" | tr -d '\n' | base64 -d
	elif [ -z "$GITHUB_BLOB_ENCODING" ] || [ "$GITHUB_BLOB_ENCODING" = "utf-8" ]; then
		printf "%s" "$GITHUB_BLOB_DATA"
	else
		echo "Unsupported GitHub blob encoding ${GITHUB_BLOB_ENCODING} for ${GITHUB_BLOB_SHA}"
		exit 1
	fi
}

search_github_branch_trees_for_chart() {
	local visit_chart="$1"
	echo "Searching GitHub branch trees under ${GIT_CHARTS_PATH}"
	GITHUB_BRANCH_PAGE=1

	while true; do
		GITHUB_BRANCH_RESPONSE=$(github_api_get_json "/repos/${GITHUB_OWNER}/${GITHUB_REPO}/branches" --get --data-urlencode "per_page=100" --data-urlencode "page=${GITHUB_BRANCH_PAGE}")
		if [ "$?" != "0" ]; then
			echo "Could not list GitHub branches for ${GITHUB_OWNER}/${GITHUB_REPO}"
			exit 1
		fi

		GITHUB_NUM_BRANCHES=$(echo "$GITHUB_BRANCH_RESPONSE" | yq -p=json '. // [] | length')
		if [ "$GITHUB_NUM_BRANCHES" -eq 0 ]; then
			break
		fi
		GITHUB_BRANCHES=$(echo "$GITHUB_BRANCH_RESPONSE" | yq -p=json -r '.[] | [(.name // ""), (.commit.sha // "")] | @tsv')

		while IFS=$'\t' read -r GITHUB_BRANCH_NAME GITHUB_BRANCH_SHA; do
			if [ -z "$GITHUB_BRANCH_NAME" ] && [ -z "$GITHUB_BRANCH_SHA" ]; then
				continue
			fi

			if [ -z "$GITHUB_BRANCH_NAME" ] || [ -z "$GITHUB_BRANCH_SHA" ]; then
				echo "Skipping GitHub branch entry: missing name or commit SHA"
				continue
			fi

			echo "Inspecting GitHub branch ${GITHUB_BRANCH_NAME}"
			GITHUB_TREE_RESPONSE=$(github_api_get_json "/repos/${GITHUB_OWNER}/${GITHUB_REPO}/git/trees/${GITHUB_BRANCH_SHA}" --get --data-urlencode "recursive=1")
			if [ "$?" != "0" ]; then
				echo "Could not inspect GitHub tree for ${GITHUB_BRANCH_NAME}"
				exit 1
			fi
			if ! printf '%s\n' "$GITHUB_TREE_RESPONSE" | yq -p=json -e '.truncated != true and ((.tree | tag) == "!!seq")' > /dev/null; then
				echo "GitHub returned an incomplete tree for ${GITHUB_BRANCH_NAME}"
				return 1
			fi

			GITHUB_TREE_CHARTS=$(echo "$GITHUB_TREE_RESPONSE" | yq -p=json -r '.tree // [] | .[] | select(.type == "blob" and (.path == "Chart.yaml" or (.path | test("/Chart\\.yaml$")))) | [(.path // ""), (.sha // "")] | @tsv')
			while IFS=$'\t' read -r GITHUB_TREE_PATH GITHUB_TREE_SHA; do
				if [ -z "$GITHUB_TREE_PATH" ] && [ -z "$GITHUB_TREE_SHA" ]; then
					continue
				fi

				if [ -z "$GITHUB_TREE_PATH" ] || [ -z "$GITHUB_TREE_SHA" ]; then
					echo "Skipping GitHub tree entry in ${GITHUB_BRANCH_NAME}: missing path or blob SHA"
					continue
				fi

				if is_chart_path_in_git_source "$GITHUB_TREE_PATH"; then
					GITHUB_TREE_CHART=$(github_blob_content "$GITHUB_TREE_SHA") || return 1
					if ! "$visit_chart" "$GITHUB_BRANCH_NAME" "$GITHUB_TREE_PATH" "$GITHUB_TREE_CHART"; then
						return
					fi
				fi
			done <<< "$GITHUB_TREE_CHARTS"
		done <<< "$GITHUB_BRANCHES"

		if [ "$GITHUB_NUM_BRANCHES" -lt 100 ]; then
			break
		fi
		GITHUB_BRANCH_PAGE=$((GITHUB_BRANCH_PAGE+1))
	done
}

normalize_catalog_version() {
	printf "%s" "$1" | tr -d '\r' | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' -e 's/^v//'
}

get_catalog_version_values_yq() {
	if ! yq -e '.catalogVersionFromValues' "$TEMPLATE_FILE" > /dev/null 2>&1; then
		echo ""
		return
	fi

	CATALOG_VERSION_CONFIG_TAG=$(yq -r '.catalogVersionFromValues | tag' "$TEMPLATE_FILE")
	if [ "$CATALOG_VERSION_CONFIG_TAG" = "!!map" ]; then
		yq -r '.catalogVersionFromValues.yq // .catalogVersionFromValues.field // ""' "$TEMPLATE_FILE"
	else
		yq -r '.catalogVersionFromValues // ""' "$TEMPLATE_FILE"
	fi
}

catalog_version_from_values_enabled() {
	CATALOG_VERSION_VALUES_YQ=$(get_catalog_version_values_yq)
	[ -n "$CATALOG_VERSION_VALUES_YQ" ] && [ "$CATALOG_VERSION_VALUES_YQ" != "null" ]
}

read_catalog_version_from_values_file() {
	VALUES_FILE="$1"
	CATALOG_VERSION_VALUES_YQ=$(get_catalog_version_values_yq)
	if [ -z "$CATALOG_VERSION_VALUES_YQ" ] || [ "$CATALOG_VERSION_VALUES_YQ" = "null" ]; then
		return 1
	fi

	RAW_CATALOG_VERSION=$(yq -r "(${CATALOG_VERSION_VALUES_YQ}) // \"\"" "$VALUES_FILE")
	STATUS="$?"
	if [ "$STATUS" != "0" ]; then
		echo "Could not read catalog version from ${VALUES_FILE} using yq expression: ${CATALOG_VERSION_VALUES_YQ}"
		exit "$STATUS"
	fi

	RAW_CATALOG_VERSION=$(printf "%s" "$RAW_CATALOG_VERSION" | tr -d '\r' | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')
	if [ -z "$RAW_CATALOG_VERSION" ] || [ "$RAW_CATALOG_VERSION" = "null" ]; then
		echo "Catalog version expression produced no value for ${APP}: ${CATALOG_VERSION_VALUES_YQ}"
		exit 1
	fi
	if printf "%s" "$RAW_CATALOG_VERSION" | grep -q '[[:space:]]'; then
		echo "Catalog version expression must produce exactly one scalar version for ${APP}: ${RAW_CATALOG_VERSION}"
		exit 1
	fi

	normalize_catalog_version "$RAW_CATALOG_VERSION"
}

normalize_github_repo_url() {
	RAW_GITHUB_REPO_URL="$1"

	if [[ "$RAW_GITHUB_REPO_URL" == git@github.com:* ]]; then
		RAW_GITHUB_REPO_URL="https://github.com/${RAW_GITHUB_REPO_URL#git@github.com:}"
	fi

	RAW_GITHUB_REPO_URL="${RAW_GITHUB_REPO_URL%.git}"
	RAW_GITHUB_REPO_URL="${RAW_GITHUB_REPO_URL%/}"

	if [[ "$RAW_GITHUB_REPO_URL" != https://github.com/*/* ]]; then
		echo "GitHub release templates require a GitHub repository URL, got '${RAW_GITHUB_REPO_URL}'"
		exit 1
	fi

	echo "$RAW_GITHUB_REPO_URL"
}

list_helm_chart_versions() {
	helm search repo "$1" --versions -o yaml
}
