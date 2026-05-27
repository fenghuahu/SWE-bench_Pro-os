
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
git reset --hard 1879807d3c30626ec02a730133ac5592cece310c
git checkout 1879807d3c30626ec02a730133ac5592cece310c
git apply -v /workspace/patch.diff
git checkout 769b4b5eec7286b7b14e179f2cc52e6b15d2d9f3 -- tool/tsh/tsh_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestMakeClient,TestReadClusterFlag,TestOptions/Incomplete_option,TestReadClusterFlag/nothing_set,TestFormatConnectCommand/no_default_user/database_are_specified,TestOptions/Forward_Agent_Local,TestFormatConnectCommand/unsupported_database_protocol,TestReadClusterFlag/TELEPORT_SITE_and_TELEPORT_CLUSTER_and_CLI_flag_is_set,_prefer_CLI,TestFetchDatabaseCreds,TestFormatConnectCommand/default_user_is_specified,TestOptions/Forward_Agent_No,TestOptions/Forward_Agent_InvalidValue,TestFormatConnectCommand/default_database_is_specified,TestReadClusterFlag/TELEPORT_SITE_set,TestOIDCLogin,TestRelogin,TestOptions/AddKeysToAgent_Invalid_Value,TestFormatConnectCommand/default_user/database_are_specified,TestOptions/Forward_Agent_Yes,TestFormatConnectCommand,TestOptions/Equals_Sign_Delimited,TestReadClusterFlag/TELEPORT_SITE_and_TELEPORT_CLUSTER_set,_prefer_TELEPORT_CLUSTER,TestOptions/Invalid_key,TestIdentityRead,TestOptions/Space_Delimited,TestReadClusterFlag/TELEPORT_CLUSTER_set,TestFailedLogin,TestOptions > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
