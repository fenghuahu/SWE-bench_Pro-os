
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
git reset --hard 0eaf98f050d86247bfe9bd7e41178865cb585060
git checkout 0eaf98f050d86247bfe9bd7e41178865cb585060
git apply -v /workspace/patch.diff
git checkout e2bd19dafa7166c96b082fb2a59eb54b4be0d778 -- internal/cache/cache_test.go internal/server/middleware/grpc/middleware_test.go internal/storage/cache/cache_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestAuditUnaryInterceptor_UpdateVariant,TestAuditUnaryInterceptor_CreateSegment,TestGetJSONHandleGetError,TestAuditUnaryInterceptor_CreateToken,TestAuditUnaryInterceptor_UpdateRollout,TestEvaluationCacheUnaryInterceptor_Evaluate,TestCacheControlUnaryInterceptor,TestAuditUnaryInterceptor_DeleteVariant,TestGetFlagCached,TestGetEvaluationRulesCached,TestAuditUnaryInterceptor_CreateDistribution,TestEvaluationUnaryInterceptor_Noop,TestEvaluationUnaryInterceptor_Evaluation,TestAuditUnaryInterceptor_UpdateRule,TestAuditUnaryInterceptor_CreateNamespace,TestGetEvaluationRules,TestAuditUnaryInterceptor_DeleteDistribution,TestValidationUnaryInterceptor,TestAuditUnaryInterceptor_DeleteNamespace,TestWithDoNotStore,TestAuditUnaryInterceptor_UpdateConstraint,TestIsDoNotStore,TestAuditUnaryInterceptor_CreateVariant,TestEvaluationCacheUnaryInterceptor_Evaluation_Variant,TestAuditUnaryInterceptor_DeleteRollout,TestEvaluationUnaryInterceptor_BatchEvaluation,TestAuditUnaryInterceptor_DeleteSegment,TestAuditUnaryInterceptor_DeleteConstraint,TestAuditUnaryInterceptor_DeleteFlag,TestAuditUnaryInterceptor_UpdateNamespace,TestAuditUnaryInterceptor_CreateRule,TestAuthMetadataAuditUnaryInterceptor,TestAuditUnaryInterceptor_UpdateFlag,TestAuditUnaryInterceptor_CreateConstraint,TestErrorUnaryInterceptor,TestEvaluationCacheUnaryInterceptor_Evaluation_Boolean,TestAuditUnaryInterceptor_UpdateSegment,TestAuditUnaryInterceptor_DeleteRule,TestGetJSONHandleUnmarshalError,TestSetJSONHandleMarshalError,TestAuditUnaryInterceptor_CreateFlag,TestAuditUnaryInterceptor_UpdateDistribution,TestAuditUnaryInterceptor_CreateRollout > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
