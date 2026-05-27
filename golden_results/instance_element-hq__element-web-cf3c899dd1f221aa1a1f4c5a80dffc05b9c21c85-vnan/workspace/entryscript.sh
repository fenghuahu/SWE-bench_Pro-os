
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
git reset --hard 973513cc758030917cb339ba35d6436bc2c7d5dd
git checkout 973513cc758030917cb339ba35d6436bc2c7d5dd
git apply -v /workspace/patch.diff
git checkout cf3c899dd1f221aa1a1f4c5a80dffc05b9c21c85 -- test/voice-broadcast/components/atoms/LiveBadge-test.tsx test/voice-broadcast/components/atoms/VoiceBroadcastHeader-test.tsx test/voice-broadcast/components/atoms/__snapshots__/LiveBadge-test.tsx.snap test/voice-broadcast/components/atoms/__snapshots__/VoiceBroadcastHeader-test.tsx.snap test/voice-broadcast/components/molecules/VoiceBroadcastPlaybackBody-test.tsx test/voice-broadcast/components/molecules/VoiceBroadcastRecordingBody-test.tsx test/voice-broadcast/components/molecules/__snapshots__/VoiceBroadcastPlaybackBody-test.tsx.snap test/voice-broadcast/components/molecules/__snapshots__/VoiceBroadcastRecordingBody-test.tsx.snap test/voice-broadcast/components/molecules/__snapshots__/VoiceBroadcastRecordingPip-test.tsx.snap test/voice-broadcast/models/VoiceBroadcastPlayback-test.ts
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh test/utils/device/clientInformation-test.ts,test/components/views/elements/ProgressBar-test.ts,test/voice-broadcast/components/molecules/VoiceBroadcastRecordingBody-test.tsx,test/voice-broadcast/components/molecules/VoiceBroadcastRecordingPip-test.ts,test/voice-broadcast/components/atoms/VoiceBroadcastHeader-test.tsx,test/voice-broadcast/components/molecules/VoiceBroadcastRecordingBody-test.ts,test/voice-broadcast/components/atoms/VoiceBroadcastHeader-test.ts,test/voice-broadcast/components/atoms/LiveBadge-test.tsx,test/voice-broadcast/components/atoms/__snapshots__/VoiceBroadcastHeader-test.tsx.snap,test/voice-broadcast/components/atoms/__snapshots__/LiveBadge-test.tsx.snap,test/voice-broadcast/components/atoms/LiveBadge-test.ts,test/voice-broadcast/components/molecules/VoiceBroadcastPlaybackBody-test.tsx,test/voice-broadcast/components/molecules/__snapshots__/VoiceBroadcastPlaybackBody-test.tsx.snap,test/audio/Playback-test.ts,test/voice-broadcast/models/VoiceBroadcastPlayback-test.ts,test/voice-broadcast/components/molecules/VoiceBroadcastPlaybackBody-test.ts,test/voice-broadcast/components/molecules/__snapshots__/VoiceBroadcastRecordingBody-test.tsx.snap,test/utils/local-room-test.ts,test/components/views/dialogs/ForwardDialog-test.ts,test/voice-broadcast/components/molecules/__snapshots__/VoiceBroadcastRecordingPip-test.tsx.snap,test/events/forward/getForwardableEvent-test.ts,test/utils/dm/createDmLocalRoom-test.ts > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
