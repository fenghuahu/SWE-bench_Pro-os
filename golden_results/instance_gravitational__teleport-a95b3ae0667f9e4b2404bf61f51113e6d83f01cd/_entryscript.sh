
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
git reset --hard 91449219e798e1440f1553738a224d50b5ac9ba1
git checkout 91449219e798e1440f1553738a224d50b5ac9ba1
git apply -v /workspace/patch.diff
git checkout a95b3ae0667f9e4b2404bf61f51113e6d83f01cd -- tool/tsh/tsh_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestKubeConfigUpdate/no_selected_cluster,TestEnvFlags/cluster_env/TELEPORT_SITE_and_TELEPORT_CLUSTER_and_CLI_flag_is_set,_prefer_CLI,TestEnvFlags/cluster_env/TELEPORT_CLUSTER_set,TestFormatConnectCommand/default_user_is_specified,TestOptions/Invalid_key,TestRelogin,TestEnvFlags/kube_cluster_env/CLI_flag_is_set,TestKubeConfigUpdate/no_tsh_path,TestKubeConfigUpdate/selected_cluster,TestFormatConnectCommand/default_database_is_specified,TestEnvFlags/cluster_env,TestEnvFlags/kube_cluster_env/TELEPORT_KUBE_CLUSTER_and_CLI_flag_is_set,_prefer_CLI,TestEnvFlags,TestMakeClient,TestResolveDefaultAddrSingleCandidate,TestEnvFlags/kube_cluster_env/TELEPORT_KUBE_CLUSTER_set,TestFailedLogin,TestEnvFlags/teleport_home_env,TestEnvFlags/teleport_home_env/TELEPORT_HOME_and_CLI_flag_is_set,_prefer_env,TestEnvFlags/teleport_home_env/CLI_flag_is_set,TestResolveNonOKResponseIsAnError,TestFormatConnectCommand/default_user/database_are_specified,TestEnvFlags/cluster_env/CLI_flag_is_set,TestResolveDefaultAddrTimeout,TestEnvFlags/kube_cluster_env,TestEnvFlags/teleport_home_env/nothing_set,TestEnvFlags/teleport_home_env/TELEPORT_HOME_set,TestEnvFlags/kube_cluster_env/nothing_set,TestKubeConfigUpdate/no_kube_clusters,TestFormatConnectCommand,TestResolveDefaultAddrNoCandidates,TestEnvFlags/cluster_env/TELEPORT_SITE_and_TELEPORT_CLUSTER_set,_prefer_TELEPORT_CLUSTER,TestOIDCLogin,TestOptions/Incomplete_option,TestOptions/Forward_Agent_Yes,TestOptions/Forward_Agent_InvalidValue,TestFormatConnectCommand/no_default_user/database_are_specified,TestResolveDefaultAddr,TestEnvFlags/cluster_env/TELEPORT_SITE_set,TestOptions/Equals_Sign_Delimited,TestOptions/Forward_Agent_Local,TestIdentityRead,TestKubeConfigUpdate,TestOptions/Forward_Agent_No,TestOptions/AddKeysToAgent_Invalid_Value,TestFetchDatabaseCreds,TestOptions/Space_Delimited,TestResolveUndeliveredBodyDoesNotBlockForever,TestKubeConfigUpdate/invalid_selected_cluster,TestOptions,TestEnvFlags/cluster_env/nothing_set,TestResolveDefaultAddrTimeoutBeforeAllRacersLaunched > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
