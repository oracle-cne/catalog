# Oracle Cloud Native Environment Application Catalog

The Oracle Cloud Native Environment Application Catalog is Helm repository
that contains a set of curated cloud native applications.

## Installation

The catalog is installed automatically by the Oracle Cloud Native Environment
CLI.  It is also possible to install the catalog from the catalog itself, by
installing the `ocne-catalog` chart.

## Support Matrix

### Supported for Oracle Cloud Native Environment 2.0

| Application                                         | Chart                       | Versions                                                             |
|-----------------------------------------------------|-----------------------------|----------------------------------------------------------------------|
| Cert Manager                                        | cert-manager                | 1.21.3<br>1.21.0<br>1.20.2<br>1.19.6<br>1.19.4<br>1.19.1<br>1.17.2<br>1.16.3<br>1.14.5<br>1.9.1 |
| Cluster API Core Controller                         | core-capi                   | 1.13.4<br>1.10.8<br>1.9.9<br>1.9.4<br>1.8.12<br>1.7.1 |
| Cluster API Kubeadm Control Plane Controller        | control-plane-capi          | 1.13.4<br>1.10.8<br>1.9.9<br>1.9.4<br>1.8.12<br>1.7.1 |
| Cluster API Kubeadm Bootstrap Controller            | bootstrap-capi              | 1.13.4<br>1.10.8<br>1.9.9<br>1.9.4<br>1.8.12<br>1.7.1 |
| Cluster API for Oracle Cloud Infrastructure         | oci-capi                    | 0.24.1<br>0.21.0<br>0.19.0<br>0.17.0<br>0.16.0<br>0.15.0 |
| Cert Manager OCI Webhook                            | cert-manager-webhook-oci    | 1.1.0                                                                |
| CoreDNS                                             | coredns                     | 2.0.0                                                                |
| CSI Driver for oVirt                                | ovirt-csi-driver            | 4.21.1<br>4.21.0<br>4.20.0                                           |
| CSI NFS Driver for Kubernetes                       | csi-driver-nfs              | 4.13.4<br>4.13.1<br>4.12.1<br>4.11.0 |
| Ceph CSI Operator                                   | ceph-csi-operator           | 0.6.0 |
| Dex                                                 | dex                         | 2.45.1<br>2.44.0<br>2.43.1<br>2.39.1                                           |
| ExternalIP Webhook                                  | externalip-webhook          | 1.0.0                                                                |
| Flannel                                             | flannel                     | 2.0.0<br>0.22.3                                                      |
| Fluent Operator                                     | fluent-operator             | 3.10.0<br>3.6.0<br>3.4.0<br>3.2.0 |
| Fluentd                                             | fluentd                     | 1.14.5                                                               |
| Grafana                                             | grafana                     | 10.2.6<br>9.2.10<br>7.5.17                                           |
| Ingress Nginx                                       | ingress-nginx               | 1.15.1<br>1.14.4<br>1.14.0<br>1.13.1<br>1.12.5<br>1.12.1<br>1.9.6    |
| Istio CRDs                                          | istio-base                  | 1.30.7<br>1.30.3<br>1.29.6<br>1.28.10<br>1.27.9<br>1.26.8<br>1.25.5<br>1.24.6<br>1.24.1<br>1.22.8<br>1.22.6<br>1.20.8<br>1.20.5 |
| Istiod                                              | istiod                      | 1.30.7<br>1.30.3<br>1.29.6<br>1.28.10<br>1.27.9<br>1.26.8<br>1.25.5<br>1.24.6<br>1.24.1<br>1.22.8<br>1.22.6<br>1.20.8<br>1.20.5 |
| Istio Egress Gateway                                | istio-egress                | 1.30.7<br>1.30.3<br>1.29.6<br>1.28.10<br>1.27.9<br>1.26.8<br>1.25.5<br>1.24.6<br>1.24.1<br>1.22.8<br>1.22.6<br>1.20.8<br>1.20.5 |
| Istio Ingress Gateway                               | istio-ingress               | 1.30.7<br>1.30.3<br>1.29.6<br>1.28.10<br>1.27.9<br>1.26.8<br>1.25.5<br>1.24.6<br>1.24.1<br>1.22.8<br>1.22.6<br>1.20.8<br>1.20.5 |
| Istio Gateway                                       | istio-gateway               | 1.30.7<br>1.30.3<br>1.29.6<br>1.28.10<br>1.27.9<br>1.26.8<br>1.25.5<br>1.24.6<br>1.24.1<br>1.22.8<br>1.22.6 |
| Istio Ztunnel                                       | istio-ztunnel               | 1.30.7<br>1.30.3<br>1.29.6<br>1.28.10<br>1.27.9<br>1.26.8<br>1.25.5<br>1.24.6<br>1.24.1 |
| Istio CNI                                           | istio-cni                   | 1.30.7<br>1.30.3<br>1.29.6<br>1.28.10<br>1.27.9<br>1.26.8<br>1.25.5<br>1.24.6<br>1.24.1 |
| Keycloak                                            | keycloak                    | 21.1.2                                                               |
| Kube Prometheus Stack                               | kube-prometheus-stack       | 0.92.1<br>0.89.0<br>0.85.0<br>0.63.0 |
| Kube Proxy                                          | kube-proxy                  | 2.0.0                                                                |
| Kube State Metrics                                  | kube-state-metrics          | 2.19.1<br>2.18.0<br>2.17.0<br>2.8.2 |
| KubeVirt                                            | kubevirt                    | 1.8.4<br>1.7.4<br>1.6.6<br>1.5.2<br>1.4.1<br>1.3.1<br>1.2.2<br>1.1.1  |
| MetalLB                                             | metallb                     | 0.16.2<br>0.16.1<br>0.15.3<br>0.15.2<br>0.13.10 |
| Multus                                              | multus                      | 4.3.0<br>4.2.1<br>4.0.2                                              |
| OAuth2 Proxy                                        | oauth2-proxy                | 7.15.4<br>7.14.3<br>7.12.0<br>7.8.0                                            |
| OCI Cloud Controller Manager                        | oci-ccm                     | 1.35.0<br>1.30.0<br>1.28.0                                                     |
| OLVM CAPI Controller Manager                        | olvm-capi                   | 1.0.0                                                                |
| OpenSearch                                          | opensearch                  | 2.15.0                                                               |
| OpenSearch Dashboards                               | opensearch-dashboards       | 2.15.0                                                               |
| Oracle Cloud Native Environment Application Catalog | ocne-catalog                | 2.0.0                                                                |
| Prometheus                                          | prometheus                  | 2.31.1                                                               |
| Prometheus Adapter                                  | prometheus-adapter          | 0.12.0<br>0.10.0                                                     |
| Prometheus Node Exporter                            | prometheus-node-exporter    | 1.12.1<br>1.10.2<br>1.9.1<br>1.6.1 |
| Rook                                                | rook                        | 1.19.7<br>1.18.0<br>1.17.7<br>1.16.6<br>1.15.9<br>1.14.12<br>1.13.10<br>1.12.3 |
| Tigera Operator with Calico                         | tigera-operator             | 1.42.3<br>3.32.1<br>1.38.1<br>1.32.12<br>1.32.4 |
| Oracle Cloud Native Environment Dashboard           | ui                          | 2.3.0<br>2.2.0<br>2.0.0                                              |
| Kubernetes Gateway API CRDs                         | kubernetes-gateway-api-crds | 1.6.1<br>1.5.1<br>1.4.0<br>1.3.0<br>1.2.1 |
| Oracle Cloud Native Environment HA Monitor          | ocne-ha-monitor             | 2.0.0                                                                |

### Supported While Upgrading From Oracle Cloud Native Environment 1.x

| Application                  | Chart           | Versions                    |
|------------------------------|-----------------|-----------------------------|
| Cert Manager                 | cert-manager    | 1.9.1                       |
| Istio CRDs                   | istio-base      | 1.19.9                      |
| Istiod                       | istiod          | 1.19.9                      |
| Istio Egress Gateway         | istio-egress    | 1.19.9                      |
| Istio Ingress Gateway        | istio-ingress   | 1.19.9                      |
| KubeVirt                     | kubevirt        | 1.0.1<br>0.59.0<br>0.58.0   |
| MetalLB                      | metallb         | 0.12.1                      |
| OCI Cloud Controller Manager | oci-ccm         | 1.27.2                      |
| Rook                         | rook            | 1.11.6<br>1.10.9            |
| Tigera Operator with Calico  | tigera-operator | 1.32.12<br>1.32.4<br>1.29.3 |

## Documentation

### Building

```
make
```

This will build all charts in the `./charts` directory and package them into
a Helm repository in `./repo`.

### Adding a Chart

To add a chart, simply add it to the `./charts` directory in a subdirectory
named for the chart and chart version.  For example, the chart `mycoolapp` at
version `2.3.4` would be put inside `./charts/mycoolapp-2.3.4`.  All charts
must be created such that the chart version and application version are
identical and are not prefixed with a 'v'.

During generation, remote dependencies with a catalog template or an existing
catalog chart are resolved to catalog application versions and linked to sibling
charts. Dependencies without a catalog application retain their upstream
repository and chart version. The build bundles these dependencies inside the
parent chart using `helm package --dependency-update`; they are not published as
separate catalog applications. Existing dependency skip settings still apply.

To adapt a dependency without publishing it as an application, add
`templates/embedded/<dependency-name>/template.yaml`. For example,
`templates/embedded/frr-k8s/template.yaml` adapts the FRR subchart used by
MetalLB. Embedded templates use the same values, image tags, patches, and chart
transformations as application templates. The source repository and version come
from the parent's dependency declaration. The adapted chart is stored under the
parent's `charts/` directory, and its dependency repository is cleared so Helm
preserves the adapted copy when packaging. Its version is normalized to its
application version, falling back to the chart version when no application
version is provided. Embedded templates take precedence over application
templates for the same dependency name and are excluded from application pattern
selection. Generate the parent application to apply them; skip settings also
skip embedded adaptation.

Template-driven chart generation can fetch source charts from a Helm repository
or from unpacked charts in a Git repository.  For Git-hosted unpacked charts,
set `repo` in the template to `git://<git url>:<path to charts>`.  For example:

```
repo: git://github.com/oracle-cne/cluster-api:charts
chart: cluster-api
```

When the Git URL does not include a scheme or an scp-style user/host prefix, the
generator clones it with `https://`.  If `CHART_VERSION` is not set, Git chart
selection uses the template `chartVersion` when present, otherwise it selects
the chart whose `appVersion` matches the requested application version.

For GitHub repositories, the generator first searches the GitHub code search API
for `appVersion: <app version>` in `Chart.yaml` files under the template's chart
path.  A search result is used only when the fetched `Chart.yaml` also has a
`name` matching the template `chart` value.  GitHub code search considers the
repository default branch, so when no default-branch match exists the generator
uses the GitHub branches and trees APIs to find the branch containing the
matching `Chart.yaml`.  Set `GITHUB_TOKEN` or `GH_TOKEN` for GitHub API access
to private repositories or when higher API rate limits are required; configure
Git credentials separately when the clone itself requires authentication.

### Application dependency generation

Templates can declare other catalog applications that must exist as separate
releases. These are distinct from Helm subchart dependencies:

```yaml
# templates/istiod/template.yaml
applicationDependencies:
  - name: istio-base
```

An omitted dependency `version` means the requested application version. An
explicit quoted version, such as `version: "1.30.3"`, pins that dependency.
For example, from the catalog directory:

```sh
./generate.sh istio-gateway 1.30.3
```

The gateway template requires `istiod`, which requires `istio-base`. Generation
walks the chain in dependency order, generates missing charts using their own
templates, and reuses matching existing charts without overwriting them. The
walk also checks dependencies of existing applications, so an existing Istiod
does not hide a missing base chart. Cycles, invalid existing chart identities,
missing templates for absent charts, and failed child generation stop the run.
Each dependency resolves its own upstream chart version; a caller's
`CHART_VERSION` override applies to the requested application only.

Generated charts record resolved application dependencies in the
`catalog.oracle.com/application-dependencies` annotation as JSON. Diff-selected
tests validate this chain against the selected Git commit before provisioning.
Older charts without the annotation use the template at that same commit.
Component suites still own installation order and functional validation; the
Istio suite installs the matching stack together. `SKIP_DEPENDENCIES` controls
Helm subchart processing and does not disable required application dependencies.

## Contributing


This project welcomes contributions from the community. Before submitting a pull request, please [review our contribution guide](./CONTRIBUTING.md)

## Security

Please consult the [security guide](./SECURITY.md) for our responsible security vulnerability disclosure process

## License

Copyright (c) 2023 Oracle and/or its affiliates.

Released under the Universal Permissive License v1.0 as shown at
<https://oss.oracle.com/licenses/upl/>.
