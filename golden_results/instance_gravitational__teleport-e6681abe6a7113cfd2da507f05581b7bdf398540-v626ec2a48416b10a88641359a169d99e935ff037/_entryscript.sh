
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
git reset --hard be52cd325af38f53fa6b6f869bc10b88160e06e2
git checkout be52cd325af38f53fa6b6f869bc10b88160e06e2
git apply -v /workspace/patch.diff
git checkout e6681abe6a7113cfd2da507f05581b7bdf398540 -- lib/events/auditwriter_test.go lib/events/emitter_test.go lib/events/stream_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestStreamerCompleteEmpty,TestAsyncEmitter/Receive,TestProtoStreamer/small_load_test_with_some_uneven_numbers,TestProtoStreamer/one_event_using_the_whole_part,TestWriterEmitter,TestAsyncEmitter/Slow,TestProtoStreamer/no_events,TestExport,TestAuditWriter,TestAsyncEmitter/Close,TestProtoStreamer/5MB_similar_to_S3_min_size_in_bytes,TestProtoStreamer,TestAuditWriter/ResumeMiddle,TestAsyncEmitter,TestAuditWriter/Backoff,TestAuditWriter/Session,TestAuditLog,TestAuditWriter/ResumeStart,TestProtoStreamer/get_a_part_per_message > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
