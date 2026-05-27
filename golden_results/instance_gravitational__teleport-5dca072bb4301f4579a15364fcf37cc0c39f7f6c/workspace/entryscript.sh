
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
git reset --hard d45e26cec6dc799afbb9eac4381d70f95c21c41f
git checkout d45e26cec6dc799afbb9eac4381d70f95c21c41f
git apply -v /workspace/patch.diff
git checkout 5dca072bb4301f4579a15364fcf37cc0c39f7f6c -- lib/kube/proxy/forwarder_test.go lib/kube/proxy/server_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestParseResourcePath//api/v1/watch/namespaces/kube-system/pods/foo,TestAuthenticate/local_user_and_remote_cluster,_no_local_kube_users_or_groups,TestAuthenticate/unsupported_user_type,TestParseResourcePath//api/v1/watch/pods,TestParseResourcePath//apis/rbac.authorization.k8s.io/v1/watch/clusterroles/foo,TestParseResourcePath//api/v1/namespaces/kube-system/pods/foo,TestParseResourcePath//api/,TestAuthenticate/local_user_and_remote_cluster,_no_tunnel,TestParseResourcePath//apis/apps/v1,TestAuthenticate/custom_kubernetes_cluster_in_remote_cluster,TestAuthenticate/authorization_failure,TestParseResourcePath//api/v1/namespaces/kube-system,TestParseResourcePath//apis,TestParseResourcePath//api/v1/watch/namespaces/kube-system/pods,TestParseResourcePath//apis/apps,TestParseResourcePath//apis/apps/v1/,TestMTLSClientCAs/1000_CAs,TestParseResourcePath//api/v1/namespaces/kube-system/pods,TestParseResourcePath//api,TestParseResourcePath//apis/rbac.authorization.k8s.io/v1/clusterroles,TestParseResourcePath//apis/apiregistration.k8s.io/v1/apiservices/foo/status,TestParseResourcePath/#00,TestMTLSClientCAs/100_CAs,TestParseResourcePath//,TestAuthenticate/remote_user_and_local_cluster,TestAuthenticate/local_user_and_cluster,_no_kubeconfig,TestAuthenticate/local_user_and_cluster,TestAuthenticate,TestParseResourcePath//api/v1/pods,TestAuthenticate/local_user_and_remote_cluster,_no_kubeconfig,TestAuthenticate/remote_user_and_remote_cluster,TestAuthenticate/custom_kubernetes_cluster_in_local_cluster,TestParseResourcePath//api/v1/watch/namespaces/kube-system,TestParseResourcePath//apis/rbac.authorization.k8s.io/v1/clusterroles/foo,TestParseResourcePath,TestParseResourcePath//apis/rbac.authorization.k8s.io/v1/watch/clusterroles,TestParseResourcePath//apis/,TestMTLSClientCAs/1_CA,TestParseResourcePath//api/v1/namespaces/kube-system/pods/foo/exec,TestParseResourcePath//api/v1,TestParseResourcePath//api/v1/nodes/foo/proxy/bar,TestAuthenticate/unknown_kubernetes_cluster_in_local_cluster,TestAuthenticate/kube_users_passed_in_request,TestParseResourcePath//apis/apps/,TestAuthenticate/local_user_and_cluster,_no_tunnel,TestMTLSClientCAs,TestAuthenticate/local_user_and_remote_cluster,TestParseResourcePath//api/v1/ > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
