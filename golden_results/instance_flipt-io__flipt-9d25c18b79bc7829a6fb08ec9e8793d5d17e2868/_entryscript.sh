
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
git reset --hard fa8f302adcde48b4a94bf45726fe4da73de5e5ab
git checkout fa8f302adcde48b4a94bf45726fe4da73de5e5ab
git apply -v /workspace/patch.diff
git checkout 9d25c18b79bc7829a6fb08ec9e8793d5d17e2868 -- internal/server/evaluation/ofrep_bridge_test.go internal/server/ofrep/evaluation_test.go internal/server/ofrep/extensions_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestBoolean_SegmentMatch_Constraint_EntityId,TestEvaluator_ErrorParsingDateTime,TestVariant_FlagNotFound,TestEvaluator_DistributionNotMatched,TestEvaluator_MatchAll_RolloutDistribution,TestEvaluator_MatchAny_NoConstraints,TestBoolean_DefaultRule_NoRollouts,TestEvaluator_MatchAll_RolloutDistribution_MultiRule,TestEvaluateFlag_Failure,TestBoolean_DefaultRuleFallthrough_WithPercentageRollout,TestBoolean_PercentageRuleMatch,TestEvaluator_RulesOutOfOrder,TestEvaluator_ErrorGettingRules,TestEvaluator_FlagDisabled_DefaultVariant,TestVariant_Success,TestOFREPEvaluationBridge_Boolean,TestEvaluateFlag_Success,Test_Server_AllowsNamespaceScopedAuthentication,TestBoolean_NonBooleanFlagError,TestVariant_EvaluateFailure_OnGetEvaluationRules,TestBoolean_SegmentMatch_MultipleSegments_WithAnd,Test_matchesNumber,TestEvaluator_MatchAll_NoDistributions_DefaultVariant,TestEvaluator_DistributionNotMatched_DefaultVariant,TestEvaluator_MatchAny_NoDistributions_DefaultVariant,TestBoolean_FlagNotFoundError,TestEvaluator_ErrorGettingDistributions,TestBatch_Success,TestGetProviderConfiguration,TestBatch_UnknownFlagType,Test_matchesDateTime,TestEvaluator_MatchAny_SingleVariantDistribution,TestEvaluator_FlagNoRules_DefaultVariant,TestBatch_InternalError_GetFlag,TestEvaluator_MultipleZeroRolloutDistributions,TestEvaluator_MatchEntityId,Test_matchesBool,TestEvaluator_NonVariantFlag,TestOFREPEvaluationBridge_Variant,TestEvaluator_MatchAll_MultipleSegments,TestEvaluator_MatchAny_RolloutDistribution,TestBoolean_SegmentMatch_MultipleConstraints,TestEvaluator_MatchAny_RolloutDistribution_MultiRule,TestVariant_FlagDisabled,TestEvaluator_FlagNoRules,TestVariant_NonVariantFlag,TestBoolean_RulesOutOfOrder,TestBoolean_PercentageRuleFallthrough_SegmentMatch,Test_matchesString,TestEvaluator_FlagDisabled,TestEvaluator_MatchAll_NoConstraints,TestEvaluator_FirstRolloutRuleIsZero,TestEvaluator_MatchAll_NoVariants_NoDistributions,TestEvaluator_MatchAll_SingleVariantDistribution,TestEvaluator_MatchAny_NoVariants_NoDistributions,TestEvaluator_ErrorParsingNumber > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
