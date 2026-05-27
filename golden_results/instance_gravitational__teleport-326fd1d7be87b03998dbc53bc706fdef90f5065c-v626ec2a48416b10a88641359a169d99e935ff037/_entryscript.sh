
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
git reset --hard b1e4f1e0324f7e89d1c3c49070a05a243bfddf99
git checkout b1e4f1e0324f7e89d1c3c49070a05a243bfddf99
git apply -v /workspace/patch.diff
git checkout 326fd1d7be87b03998dbc53bc706fdef90f5065c -- tool/tsh/tsh_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestFormatConnectCommand/default_database_is_specified,TestRelogin,TestMakeClient,TestFetchDatabaseCreds,TestKubeConfigUpdate/no_tsh_path,TestOptions/Incomplete_option,TestResolveDefaultAddrSingleCandidate,TestOptions/Forward_Agent_No,TestOptions/Invalid_key,TestReadClusterFlag/TELEPORT_SITE_and_TELEPORT_CLUSTER_and_CLI_flag_is_set,_prefer_CLI,TestOptions/Forward_Agent_Yes,TestOptions/Equals_Sign_Delimited,TestFailedLogin,TestKubeConfigUpdate/invalid_selected_cluster,TestOptions/Forward_Agent_Local,TestKubeConfigUpdate/no_selected_cluster,TestOptions/AddKeysToAgent_Invalid_Value,TestResolveDefaultAddr,TestReadTeleportHome/Environment_not_is_set,TestResolveUndeliveredBodyDoesNotBlockForever,TestResolveDefaultAddrTimeoutBeforeAllRacersLaunched,TestOIDCLogin,TestKubeConfigUpdate,TestResolveNonOKResponseIsAnError,TestResolveDefaultAddrTimeout,TestFormatConnectCommand/default_user/database_are_specified,TestIdentityRead,TestReadClusterFlag/TELEPORT_SITE_and_TELEPORT_CLUSTER_set,_prefer_TELEPORT_CLUSTER,TestOptions,TestKubeConfigUpdate/selected_cluster,TestReadTeleportHome/Environment_is_set,TestOptions/Space_Delimited,TestFormatConnectCommand/unsupported_database_protocol,TestReadClusterFlag/nothing_set,TestReadTeleportHome,TestFormatConnectCommand/default_user_is_specified,TestReadClusterFlag/TELEPORT_CLUSTER_set,TestFormatConnectCommand,TestReadClusterFlag,TestReadClusterFlag/TELEPORT_SITE_set,TestOptions/Forward_Agent_InvalidValue,TestResolveDefaultAddrNoCandidates,TestKubeConfigUpdate/no_kube_clusters,TestFormatConnectCommand/no_default_user/database_are_specified > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
