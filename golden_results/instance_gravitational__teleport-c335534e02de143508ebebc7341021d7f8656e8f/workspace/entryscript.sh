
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
git reset --hard cc3c38d7805e007b25afe751d3690f4e51ba0a0f
git checkout cc3c38d7805e007b25afe751d3690f4e51ba0a0f
git apply -v /workspace/patch.diff
git checkout c335534e02de143508ebebc7341021d7f8656e8f -- tool/tsh/proxy_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestOptions/Forward_Agent_Yes,TestProxySSHDial,TestFormatConnectCommand/default_database_is_specified,TestEnvFlags/cluster_env/TELEPORT_SITE_and_TELEPORT_CLUSTER_set,_prefer_TELEPORT_CLUSTER,TestEnvFlags/teleport_home_env/TELEPORT_HOME_set,TestEnvFlags/kube_cluster_env/nothing_set,TestOptions,TestEnvFlags/kube_cluster_env/TELEPORT_KUBE_CLUSTER_set,TestOptions/Equals_Sign_Delimited,TestEnvFlags/teleport_home_env/CLI_flag_is_set,TestKubeConfigUpdate/invalid_selected_cluster,TestOptions/Forward_Agent_InvalidValue,TestEnvFlags/cluster_env/TELEPORT_SITE_set,TestEnvFlags/cluster_env/TELEPORT_CLUSTER_set,TestLoginIdentityOut,TestResolveDefaultAddr,TestResolveDefaultAddrTimeoutBeforeAllRacersLaunched,TestIdentityRead,TestOptions/Invalid_key,TestEnvFlags/cluster_env,TestKubeConfigUpdate/selected_cluster,TestFailedLogin,TestOIDCLogin,TestFormatConnectCommand/default_user_is_specified,TestKubeConfigUpdate,TestResolveUndeliveredBodyDoesNotBlockForever,TestEnvFlags/cluster_env/nothing_set,TestEnvFlags/cluster_env/CLI_flag_is_set,TestEnvFlags/kube_cluster_env/CLI_flag_is_set,TestFormatConnectCommand,TestFormatConnectCommand/default_user/database_are_specified,TestRelogin,TestEnvFlags/teleport_home_env/TELEPORT_HOME_and_CLI_flag_is_set,_prefer_env,TestMakeClient,TestKubeConfigUpdate/no_kube_clusters,TestOptions/Incomplete_option,TestOptions/Forward_Agent_Local,TestEnvFlags/kube_cluster_env,TestResolveDefaultAddrSingleCandidate,TestEnvFlags/cluster_env/TELEPORT_SITE_and_TELEPORT_CLUSTER_and_CLI_flag_is_set,_prefer_CLI,TestEnvFlags/teleport_home_env/nothing_set,TestOptions/Space_Delimited,TestResolveNonOKResponseIsAnError,TestFormatConnectCommand/no_default_user/database_are_specified,TestKubeConfigUpdate/no_selected_cluster,TestEnvFlags/teleport_home_env,TestOptions/Forward_Agent_No,TestOptions/AddKeysToAgent_Invalid_Value,TestResolveDefaultAddrNoCandidates,TestResolveDefaultAddrTimeout,TestKubeConfigUpdate/no_tsh_path,TestEnvFlags,TestEnvFlags/kube_cluster_env/TELEPORT_KUBE_CLUSTER_and_CLI_flag_is_set,_prefer_CLI > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
