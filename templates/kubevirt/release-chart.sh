#!/bin/bash
set -euo pipefail

resources="$1"
chart="$2"
version="$3"
template_dir="${0%/*}"
: "${4:?Specify the supported Kubernetes version range for KubeVirt}"

mkdir -p "$chart/crds" "$chart/templates"
echo "apiVersion: v2" > "$chart/Chart.yaml"
TAG="v$version" yq '.values | .image.tag = strenv(TAG)' "$template_dir/template.yaml" > "$chart/values.yaml"
cp "$template_dir/kubevirt.yaml" "$chart/templates/"

yq -e 'select(.kind == "CustomResourceDefinition")' "$resources" > "$chart/crds/crds.yaml"
yq -e 'select(.kind == "PriorityClass")' "$resources" > "$chart/templates/priorityclass.yaml"

# Helm owns the namespace. Keep the operator bindings without aggregating
# KubeVirt administration into the cluster-wide admin role.
yq -e 'select(.kind == "ServiceAccount" or .kind == "Role" or .kind == "RoleBinding" or
              .kind == "ClusterRoleBinding" or (.kind == "ClusterRole" and .metadata.name == "kubevirt-operator")) |
       (.. | select(tag == "!!map") | select(.namespace == "kubevirt") | .namespace) = "{{ .Release.Namespace }}"' \
    "$resources" > "$chart/templates/rbac.yaml"

deployment="$chart/templates/deployment.yaml"
for component in api controller handler launcher exportproxy exportserver; do
    echo "# extra-image: {{ .Values.image.repository }}/virt-$component:{{ .Values.image.tag }}"
done > "$deployment"
yq -e 'select(.kind == "Deployment" and .metadata.name == "virt-operator") |
       .metadata.namespace = "{{ .Release.Namespace }}" |
       "node-role.kubernetes.io/control-plane" as $current |
       "node-role.kubernetes.io/master" as $legacy |
       del(.spec.template.spec.affinity.nodeAffinity.requiredDuringSchedulingIgnoredDuringExecution.nodeSelectorTerms |
           select(any_c((.matchExpressions | length) == 1 and .matchExpressions[0].key == $current and .matchExpressions[0].operator == "Exists")) |
           .[] | select((.matchExpressions | length) == 1 and .matchExpressions[0].key == $legacy and .matchExpressions[0].operator == "Exists")) |
       del(.spec.template.spec.tolerations |
           select(any_c(.key == $current and .operator == "Exists" and .effect == "NoSchedule")) |
           .[] | select(.key == $legacy and .operator == "Exists" and .effect == "NoSchedule")) |
       (.spec.template.spec.containers[] | select(.name == "virt-operator")) |= (
         .image = "{{ .Values.image.repository }}/virt-operator:{{ .Values.image.tag }}" |
         .imagePullPolicy = "{{ .Values.image.pullPolicy }}" |
         (.env[] | select(.name == "VIRT_OPERATOR_IMAGE").value) = .image
       )' "$resources" >> "$deployment"
