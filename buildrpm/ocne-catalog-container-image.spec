%global debug_package %{nil}
%global _buildhost          build-ol%{?oraclelinux}-%{?_arch}.oracle.com
%global registry container-registry.oracle.com/olcne
%global _name ocne-catalog
%global catalog_release 37%{?dist}
%global rpm_name %{_name}-%{version}-%{catalog_release}.%{_build_arch}
%global docker_tag %{registry}/%{_name}:v%{version}

Name:		%{_name}-container-image
Version:	2.0.0
Release:	36%{?dist}
Summary:	An on-disk Helm chart repository

Group:		Development/Tools
License:	UPL 1.0
Source0:	%{name}-%{version}.tar.bz2

%description
An on-disk Helm chart repository

%prep
%setup -q

%build
yum clean all
yumdownloader --destdir=${PWD}/rpms %{rpm_name}

docker build --pull --squash --build-arg https_proxy=${https_proxy} \
	-t %{docker_tag} -f ./olm/builds/Dockerfile .
docker save -o %{_name}.tar %{docker_tag}

%install
%__install -D -m 644 %{_name}.tar %{buildroot}/usr/local/share/olcne/%{_name}.tar

%files
/usr/local/share/olcne/%{_name}.tar

%clean

%changelog
* Tue Dec 15 2026 Oracle Cloud Native Environment Authors <noreply@oracle.com> - 2.0.0-36
- Package catalog release 37 with Dex 2.46.0

* Thu Nov 26 2026 Daniel Krasinski <daniel.krasinski@oracle.com> - 2.0.0-36
- Update ingress-nginx container image
- Add Istio 1.30.7

* Fri Nov 20 2026 Daniel Krasinski <daniel.krasinski@oracle.com> - 2.0.0-35
- Update Grafana 10.2.6 container image

* Mon Oct 12 2026 Daniel Krasinski <daniel.krasinski@oracle.com> - 2.0.0-34
- Respin with latest base image

* Mon Aug 24 2026 Daniel Krasinski <daniel.krasinski@oracle.com> - 2.0.0-33
- Added cert-manager 1.19.6
- Added cert-manager 1.20.2
- Added cert-manager 1.21.0
- Added Dex 2.45.1
- Added Fluent Operator 3.10.0
- Added ingress-nginx 1.15.1
- Added Istio 1.25.5
- Added Istio 1.26.8
- Added Istio 1.27.9
- Added Istio 1.28.10
- Added Istio 1.29.6
- Added Istio 1.30.3
- Added kube-prometheus-stack 0.92.1
- Added Kubernetes Gateway API 1.5.1
- Added Kubernetes Gateway API 1.6.1
- Added kube-state-metrics 2.19.1
- Added KubeVirt 1.6.6
- Added KubeVirt 1.7.4
- Added KubeVirt 1.8.4
- Added MetalLB 0.16.1
- Added Multus CNI 4.3.0
- Added NFS CSI Driver 4.13.4
- Added OAuth2 Proxy 7.15.4
- Added Prometheus Node Exporter 1.12.1
- Added Rook 1.19.7
- Added Tigera Operator 1.42.3

* Thu Mar 26 2026 Prasad Shirodkar <prasad.shirodkar@oracle.com> - 2.0.0-32
- Removed duplicate labels in the oVirt CSI Driver chart.

* Fri Dec 12 2025 Daniel Krasinski <daniel.krasinski@oracle.com> - 2.0.0-31
- Added HA Monitor application for managing keepalived/nginx configuration with VIP based deployments

* Mon Dec 01 2025 Daniel Krasinski <daniel.krasinski@oracle.com> - 2.0.0-30
- Update MetalLb to 0.15.2-1

* Tue Oct 28 2025 Daniel Krasinski <daniel.krasinski@oracle.com> - 2.0.0-29
- Fix the readme for the UI version 2.3.0

* Thu Oct 02 2025 Daniel Krasinski <daniel.krasinski@oracle.com> - 2.0.0-28
- Use container-registry.oracle.com/olcne/ock:base-image as the base image

* Tue Aug 19 2025 Murali Annamneni <murali.annamneni@oracle.com> - 2.0.0-27
- Add grafana-10.2.6 chart

* Fri Aug 15 2025 Thomas Tanaka <thomas.tanaka@oracle.com> - 2.0.0-26
- Update kubevirt images 0.58, 0.59, 1.0.1, 1.1.1

* Wed Aug 13 2025 Murali Annamneni <murali.annamneni@oracle.com> - 2.0.0-25
- Add istio-1.20.8 helm charts

* Tue Aug 12 2025 Michael Gianatassio <michael.gianatassio@oracle.com> - 2.0.0-24
- Add grafana 9.2.10 helm chart

* Tue Jul 22 2025 Paul Mackin <paul.mackin@oracle.com> - 2.0.0-23
- Add ovirt-csi-driver 4.21.0-alpha1.  Update ovirt-csi-driver logos

* Fri Jul 18 2025 Thomas Tanaka <thomas.tanaka@oracle.com> - 2.0.0-22
- Update Kubevirt charts to 1.5.2

* Wed Jul 16 2025 Murali Annamneni <murali.annamneni@oracle.com> - 2.0.0-21
- Add istio-1.22.8 and 1.24.6 helm charts

* Wed Jul 02 2025 Daniel Krasinski <daniel.krasinski@oraclelcom> - 2.0.0-20
- Bump nginx to 1.24

* Fri Jun 27 2025 Daniel Krasinski <daniel.krasinski@oracle.com> - 2.0.0-19
- Update supported Kubernetes version ranges to include 1.32

* Thu Jun 26 2025 Murali Annamneni <murali.annamneni@oracle.com> - 2.0.0-18
- Update UI charts to 2.2.0

* Tue Jun 17 2025 Paul Mackin <paul.mackin@oracle.com> - 2.0.0-17
- Update olvm-capi chart to use image in OCR

* Mon May 12 2025 Paul Mackin <paul.mackin@oracle.com> - 2.0.0-16
- Update CRDs for olvm-capi chart

* Thu May 1 2025 Paul Mackin <paul.mackin@oracle.com> - 2.0.0-15
- Add kubernetes version to the Chart.yaml file for olvm-capi

* Thu May 1 2025 Paul Mackin <paul.mackin@oracle.com> - 2.0.0-14
- Add olvm-capi-1.0.0 to the catalog

* Sat Apr 05 2025 Daniel Krasinski <daniel.krasinski@oracle.com> - 2.0.0-13
- Use common base image

* Thu Mar 06 2025 Prasad Shirodkar <prasad.shirodkar@oracle.com> - 2.0.0-12
- Added Kubernetes Gateway API CRDs 1.2.1

* Thu Mar 06 2025 Prasad Shirodkar <prasad.shirodkar@oracle.com> - 2.0.0-11
- Support DaemonSet for istio-ingress charts for 1.19.9 and 1.20.5

* Sun Feb 23 2025 Daniel Krasinski <daniel.krasinski@oracle.com> - 2.0.0-10
- Add Flannel with floating tag
- Update Cluster API controllers
- Update Cert Manager
- Update OCI-CCM

* Wed Jan 29 2025 Daniel Krasinski <daniel.krasinski@oracle.com> - 2.0.0-9
- Add CoreDNS
- Add Kube-Proxy

* Wed Nov 20 2024 Daniel Krasinski <daniel.krasinski@oracle.com> - 2.0.0-8
- Improved some documentation

* Thu Oct 31 2024 Michael Gianatassio <michael.gianatassio@oracle.com> - 2.0.0-7
- Replace fluent-operator 2.5.0 with 3.2.0

* Wed Oct 23 2024 Michael Gianatassio <michael.gianatassio@oracle.com> - 2.0.0-6
- Add Fluentd
- Add Istio 1.19
- Remove requirement for Istio from Grafana

* Thu Oct 10 2024 Daniel Krasinski <daniel.krasinski@oracle.com> - 2.0.0-5
- Add several applications

* Thu Sep 12 2024 Raaghav Wadhawan <raaghav.w.wadhawan@oracle.com> 2.0.0-4
- Update Dex and cert-manager-webhook-oci icons.

* Tue Sep 10 2024 Zaid Abdulrehman <zaid.a.abdulrehman@oracle.com> 2.0.0-3
- Change UI and catalog to use fully qualified images

* Fri Sep 06 2024 Daniel Krasinski <daniel.krasinski@oracle.com> 2.0.0-2
- Correct a few applications that did not properly annotate their container images

* Fri Aug 30 2024 Daniel Krasinski <daniel.krasinski@oracle.com> 2.0.0-1
- Applications for Oracle Cloud Native Environment
