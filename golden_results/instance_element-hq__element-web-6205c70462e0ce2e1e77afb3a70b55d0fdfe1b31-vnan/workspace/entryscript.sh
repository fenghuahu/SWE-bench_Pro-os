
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
git reset --hard 6bc4523cf7c2c48bdf76b7a22e12e078f2c53f7f
git checkout 6bc4523cf7c2c48bdf76b7a22e12e078f2c53f7f
git apply -v /workspace/patch.diff
git checkout 6205c70462e0ce2e1e77afb3a70b55d0fdfe1b31 -- test/voice-broadcast/models/VoiceBroadcastPlayback-test.ts test/voice-broadcast/utils/determineVoiceBroadcastLiveness-test.ts
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh test/useTopic-test.ts,test/components/views/typography/Caption-test.ts,test/voice-broadcast/utils/determineVoiceBroadcastLiveness-test.ts,test/utils/location/parseGeoUri-test.ts,test/components/views/settings/devices/DeviceDetails-test.ts,test/voice-broadcast/models/VoiceBroadcastPlayback-test.ts,test/stores/room-list/algorithms/Algorithm-test.ts,test/utils/beacon/bounds-test.ts,test/components/views/context_menus/EmbeddedPage-test.ts,test/components/structures/auth/ForgotPassword-test.ts,test/toasts/IncomingCallToast-test.ts,test/components/views/dialogs/ChangelogDialog-test.ts,test/theme-test.ts,test/components/views/settings/tabs/user/SessionManagerTab-test.ts > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
