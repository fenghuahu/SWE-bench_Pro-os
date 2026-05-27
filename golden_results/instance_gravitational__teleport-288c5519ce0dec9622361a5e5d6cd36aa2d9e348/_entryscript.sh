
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
git reset --hard dafcf377a004506ff840d713bfd7359848ef7b8b
git checkout dafcf377a004506ff840d713bfd7359848ef7b8b
git apply -v /workspace/patch.diff
git checkout 288c5519ce0dec9622361a5e5d6cd36aa2d9e348 -- tool/tctl/common/auth_command_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestAuthSignKubeconfig/k8s_proxy_running_locally_without_public_addr,TestAuthSignKubeconfig/--kube-cluster_specified_with_invalid_cluster,TestDatabaseServerResource/get_specific_database_server,TestAuthSignKubeconfig/--kube-cluster_specified_with_valid_cluster,TestGenerateDatabaseKeys/database_certificate,TestCheckKubeCluster/local_cluster,_empty_kube_cluster,TestCheckKubeCluster/remote_cluster,_empty_kube_cluster,TestTrimDurationSuffix/trim_minutes/seconds,TestCheckKubeCluster/local_cluster,_invalid_kube_cluster,TestAuthSignKubeconfig/k8s_proxy_running_locally_with_public_addr,TestTrimDurationSuffix,TestDatabaseResource,TestTrimDurationSuffix/trim_seconds,TestTrimDurationSuffix/does_not_trim_non-zero_suffix,TestGenerateDatabaseKeys/mongodb_certificate,TestAppResource,TestDatabaseServerResource/get_all_database_servers,TestCheckKubeCluster/local_cluster,_valid_kube_cluster,TestCheckKubeCluster/local_cluster,_empty_kube_cluster,_no_registered_kube_clusters,TestAuthSignKubeconfig/--proxy_specified,TestCheckKubeCluster,TestGenerateDatabaseKeys/database_certificate_multiple_SANs,TestAuthSignKubeconfig/k8s_proxy_from_cluster_info,TestCheckKubeCluster/non-k8s_output_format,TestGenerateDatabaseKeys,TestCheckKubeCluster/remote_cluster,_non-empty_kube_cluster,TestDatabaseServerResource,TestTrimDurationSuffix/does_not_trim_zero_in_the_middle,TestAuthSignKubeconfig,TestDatabaseServerResource/remove_database_server > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
