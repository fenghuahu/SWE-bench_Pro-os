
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
git reset --hard ad00c6c789bdac9b04403889d7ed426242205d64
git checkout ad00c6c789bdac9b04403889d7ed426242205d64
git apply -v /workspace/patch.diff
git checkout 82185f232ae8974258397e121b3bc2ed0c3729ed -- tool/tsh/tsh_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestFormatConnectCommand/default_user_is_specified,TestReadClusterFlag/TELEPORT_CLUSTER_set,TestOptions/Invalid_key,TestFailedLogin,TestReadClusterFlag/TELEPORT_SITE_and_TELEPORT_CLUSTER_set,_prefer_TELEPORT_CLUSTER,TestKubeConfigUpdate/invalid_selected_cluster,TestOptions/Incomplete_option,TestKubeConfigUpdate/selected_cluster,TestKubeConfigUpdate,TestKubeConfigUpdate/no_tsh_path,TestIdentityRead,TestOptions/Forward_Agent_Yes,TestOptions/Forward_Agent_InvalidValue,TestMakeClient,TestOptions/Equals_Sign_Delimited,TestReadClusterFlag/nothing_set,TestReadClusterFlag/TELEPORT_SITE_and_TELEPORT_CLUSTER_and_CLI_flag_is_set,_prefer_CLI,TestKubeConfigUpdate/no_kube_clusters,TestRelogin,TestOptions,TestKubeConfigUpdate/no_selected_cluster,TestFormatConnectCommand/default_user/database_are_specified,TestFormatConnectCommand/default_database_is_specified,TestFetchDatabaseCreds,TestOptions/Forward_Agent_Local,TestFormatConnectCommand/no_default_user/database_are_specified,TestOptions/AddKeysToAgent_Invalid_Value,TestOptions/Forward_Agent_No,TestOIDCLogin,TestReadClusterFlag,TestFormatConnectCommand/unsupported_database_protocol,TestOptions/Space_Delimited,TestReadClusterFlag/TELEPORT_SITE_set,TestFormatConnectCommand > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
