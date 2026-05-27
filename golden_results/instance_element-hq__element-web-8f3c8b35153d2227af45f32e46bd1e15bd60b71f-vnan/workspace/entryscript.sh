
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
git reset --hard 2d0319ec1b0298fdb0e02afc3109c40cd0cebe65
git checkout 2d0319ec1b0298fdb0e02afc3109c40cd0cebe65
git apply -v /workspace/patch.diff
git checkout 8f3c8b35153d2227af45f32e46bd1e15bd60b71f -- test/components/views/rooms/__snapshots__/ExtraTile-test.tsx.snap
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh test/components/structures/ThreadPanel-test.ts,test/components/structures/LegacyCallEventGrouper-test.ts,test/utils/SessionLock-test.ts,test/components/views/context_menus/EmbeddedPage-test.ts,test/stores/room-list/algorithms/list-ordering/NaturalAlgorithm-test.ts,test/components/views/dialogs/InviteDialog-test.ts,test/components/views/voip/LegacyCallView/LegacyCallViewButtons-test.ts,test/components/views/rooms/ExtraTile-test.ts,test/components/views/rooms/__snapshots__/ExtraTile-test.tsx.snap,test/components/views/rooms/MessageComposer-test.ts,test/components/views/messages/MBeaconBody-test.ts,test/components/views/right_panel/VerificationPanel-test.ts,test/components/views/elements/ProgressBar-test.ts,test/components/views/dialogs/AccessSecretStorageDialog-test.ts,test/components/views/elements/AccessibleButton-test.ts,test/components/views/dialogs/CreateRoomDialog-test.ts,test/components/structures/MatrixChat-test.ts > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
