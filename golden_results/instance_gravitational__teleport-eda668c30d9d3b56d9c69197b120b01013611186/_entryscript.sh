
export PYTEST_ADDOPTS="--tb=short -v --continue-on-collection-errors --reruns=3"
export UV_HTTP_TIMEOUT=60
export http_proxy=http://proxy.ims.intel.com:911
export https_proxy=http://proxy.ims.intel.com:911
export HTTP_PROXY=http://proxy.ims.intel.com:911
export HTTPS_PROXY=http://proxy.ims.intel.com:911
export no_proxy=localhost,127.0.0.1
export GOPROXY=https://proxy.golang.org,direct
export GONOSUMCHECK=*
# Start Redis if available (needed for NodeBB tests)
if command -v redis-server &> /dev/null; then
    redis-server --daemonize yes 2>/dev/null || true
    # Wait for Redis to be ready
    for i in $(seq 1 10); do
        redis-cli ping &>/dev/null && break
        sleep 0.5
    done
fi
# Start MongoDB if available (needed for NodeBB tests)
if command -v mongod &> /dev/null; then
    mongod --fork --logpath /var/log/mongod.log --dbpath /data/db 2>/dev/null || true
fi
# apply patch
cd /app
git reset --hard 4f6f52f86d65f506d1884a9f56bcd919a8744734
git checkout 4f6f52f86d65f506d1884a9f56bcd919a8744734
git apply -v /workspace/patch.diff
git checkout eda668c30d9d3b56d9c69197b120b01013611186 -- lib/kube/proxy/forwarder_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestAuthenticate/local_user_and_cluster,_no_tunnel,TestParseResourcePath//,TestGetKubeCreds/proxy_service,_no_kube_creds,TestAuthenticate/local_user_and_remote_cluster,_no_local_kube_users_or_groups,TestGetServerInfo/GetServerInfo_gets_correct_public_addr_with_PublicAddr_set,TestParseResourcePath//apis/,TestMTLSClientCAs,TestAuthenticate/custom_kubernetes_cluster_in_local_cluster,TestParseResourcePath,TestParseResourcePath//api/v1/namespaces/kube-system/pods/foo/exec,TestParseResourcePath//apis,TestGetKubeCreds/kubernetes_service,_with_kube_creds,TestParseResourcePath//api/v1/namespaces/kube-system,TestAuthenticate/remote_user_and_local_cluster,TestParseResourcePath//apis/apps/v1,TestParseResourcePath//apis/rbac.authorization.k8s.io/v1/clusterroles/foo,TestAuthenticate/local_user_and_remote_cluster,_no_kubeconfig,TestGetKubeCreds/legacy_proxy_service,_with_kube_creds,TestParseResourcePath//api/v1/watch/namespaces/kube-system/pods/foo,TestAuthenticate/unsupported_user_type,TestNewClusterSessionLocal,TestClusterSessionDial,TestParseResourcePath//api/v1,TestParseResourcePath//apis/rbac.authorization.k8s.io/v1/clusterroles,TestParseResourcePath//apis/rbac.authorization.k8s.io/v1/watch/clusterroles/foo,TestParseResourcePath//apis/apps/,TestGetServerInfo/GetServerInfo_gets_listener_addr_with_PublicAddr_unset,TestParseResourcePath//api/v1/namespaces/kube-system/pods,TestParseResourcePath//apis/rbac.authorization.k8s.io/v1/watch/clusterroles,TestAuthenticate/remote_user_and_remote_cluster,TestNewClusterSessionRemote,TestParseResourcePath//api/v1/watch/namespaces/kube-system,TestParseResourcePath//api/v1/,TestParseResourcePath//api/v1/namespaces/kube-system/pods/foo,TestParseResourcePath//api/,TestParseResourcePath//api/v1/pods,TestGetKubeCreds/legacy_proxy_service,_no_kube_creds,TestParseResourcePath//api/v1/watch/namespaces/kube-system/pods,TestAuthenticate/local_user_and_remote_cluster,TestParseResourcePath//apis/apiregistration.k8s.io/v1/apiservices/foo/status,TestGetKubeCreds/Missing_cluster_does_not_fail_operation,TestParseResourcePath//apis/apps/v1/,TestParseResourcePath//apis/apps,TestGetKubeCreds/proxy_service,_with_kube_creds,TestGetKubeCreds,TestAuthenticate/authorization_failure,TestParseResourcePath/#00,TestMTLSClientCAs/1_CA,TestNewClusterSessionDirect,TestParseResourcePath//api,TestGetKubeCreds/kubernetes_service,_no_kube_creds,TestAuthenticate/local_user_and_cluster,TestAuthenticate/kube_users_passed_in_request,TestAuthenticate,TestParseResourcePath//api/v1/watch/pods,TestAuthenticate/local_user_and_cluster,_no_kubeconfig,TestAuthenticate/local_user_and_remote_cluster,_no_tunnel,TestGetServerInfo,TestMTLSClientCAs/100_CAs,TestParseResourcePath//api/v1/nodes/foo/proxy/bar,TestAuthenticate/custom_kubernetes_cluster_in_remote_cluster,TestMTLSClientCAs/1000_CAs,TestAuthenticate/unknown_kubernetes_cluster_in_local_cluster > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
