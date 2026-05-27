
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
git reset --hard 1a6a284bc124d579c44053a6b0435cd20ead715c
git checkout 1a6a284bc124d579c44053a6b0435cd20ead715c
git apply -v /workspace/patch.diff
git checkout f78257235ec3429ef42af6687738cd327ec77ce8 -- log/log_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestLevelThreshold,TestInvalidRegex,TestLevelThreshold/errorLogLevel,TestEntryDataValues/map_value,TestEntryMessage,TestLevels/undefinedAcceptedLevels,TestEntryDataValues/match_on_key,TestLevels,TestEntryDataValues,TestEntryDataValues/string_value,TestLevels/definedAcceptedLevels,TestLog,TestLevelThreshold/unknownLogLevel > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
