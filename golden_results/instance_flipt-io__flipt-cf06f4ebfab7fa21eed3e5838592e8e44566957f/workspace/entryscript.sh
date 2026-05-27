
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
git reset --hard 962f8d028e1a2e1dd8a87035d7d8d85eb6665eaf
git checkout 962f8d028e1a2e1dd8a87035d7d8d85eb6665eaf
git apply -v /workspace/patch.diff
git checkout cf06f4ebfab7fa21eed3e5838592e8e44566957f -- server/evaluator_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestEvaluate_FlagNoRules,TestEvaluate_FlagNotFound,TestBatchEvaluate_FlagNotFound,TestEvaluate_MatchAll_NoVariants_NoDistributions,TestEvaluate_MatchAll_RolloutDistribution,TestEvaluate_MatchAll_RolloutDistribution_MultiRule,TestEvaluate_MatchAny_NoVariants_NoDistributions,TestEvaluate_MatchAny_SingleVariantDistribution,Test_matchesBool,TestValidationUnaryInterceptor,TestEvaluate_MatchAll_NoConstraints,TestBatchEvaluate,TestEvaluate_RulesOutOfOrder,Test_matchesString,TestEvaluate_MatchAny_NoConstraints,TestEvaluate_MatchAny_RolloutDistribution_MultiRule,TestEvaluate_MatchAny_RolloutDistribution,TestEvaluate_FirstRolloutRuleIsZero,TestErrorUnaryInterceptor,TestEvaluate_MultipleZeroRolloutDistributions,Test_matchesNumber,TestEvaluate_FlagDisabled,TestEvaluate_MatchAll_SingleVariantDistribution,TestBatchEvaluate_FlagNotFoundExcluded > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
