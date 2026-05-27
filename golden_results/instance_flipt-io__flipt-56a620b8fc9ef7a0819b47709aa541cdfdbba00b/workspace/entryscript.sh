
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
git reset --hard 32864671f44b7bbd9edc8e2bc1d6255906c31f5b
git checkout 32864671f44b7bbd9edc8e2bc1d6255906c31f5b
git apply -v /workspace/patch.diff
git checkout 56a620b8fc9ef7a0819b47709aa541cdfdbba00b -- internal/config/config_test.go internal/server/audit/audit_test.go internal/server/audit/webhook/client_test.go internal/server/audit/webhook/webhook_test.go internal/server/middleware/grpc/support_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestSegment,TestCacheUnaryInterceptor_Evaluation_Boolean,TestAuditUnaryInterceptor_CreateRule,TestAuditUnaryInterceptor_DeleteRule,TestCacheUnaryInterceptor_CreateVariant,TestAuditUnaryInterceptor_UpdateSegment,TestVariant,TestAuditUnaryInterceptor_UpdateFlag,TestAuditUnaryInterceptor_DeleteConstraint,TestAuditUnaryInterceptor_UpdateRollout,TestCacheUnaryInterceptor_Evaluation_Variant,TestAuditUnaryInterceptor_DeleteSegment,TestAuditUnaryInterceptor_DeleteFlag,TestAuditUnaryInterceptor_DeleteVariant,TestEvaluationUnaryInterceptor_Evaluation,TestAuditUnaryInterceptor_CreateSegment,TestConstraint,TestCacheUnaryInterceptor_UpdateFlag,TestAuditUnaryInterceptor_CreateFlag,TestFlag,TestValidationUnaryInterceptor,TestEvaluationUnaryInterceptor_BatchEvaluation,TestAuditUnaryInterceptor_CreateConstraint,TestErrorUnaryInterceptor,TestAuditUnaryInterceptor_UpdateConstraint,TestGRPCMethodToAction,TestSink,TestCacheUnaryInterceptor_UpdateVariant,TestAuditUnaryInterceptor_DeleteRollout,TestNamespace,TestAuditUnaryInterceptor_UpdateRule,TestAuthMetadataAuditUnaryInterceptor,TestCacheUnaryInterceptor_DeleteVariant,TestSinkSpanExporter,TestLoad,TestAuditUnaryInterceptor_UpdateVariant,TestCacheUnaryInterceptor_Evaluate,TestDistribution,TestAuditUnaryInterceptor_CreateRollout,TestHTTPClient_Failure,TestAuditUnaryInterceptor_DeleteDistribution,TestAuditUnaryInterceptor_UpdateNamespace,TestHTTPClient_Success,TestCacheUnaryInterceptor_DeleteFlag,TestAuditUnaryInterceptor_CreateToken,TestChecker,TestAuditUnaryInterceptor_CreateNamespace,TestHTTPClient_Success_WithSignedPayload,TestAuditUnaryInterceptor_CreateVariant,TestAuditUnaryInterceptor_CreateDistribution,TestAuditUnaryInterceptor_DeleteNamespace,TestRule,TestEvaluationUnaryInterceptor_Noop,TestAuditUnaryInterceptor_UpdateDistribution,TestCacheUnaryInterceptor_GetFlag > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
