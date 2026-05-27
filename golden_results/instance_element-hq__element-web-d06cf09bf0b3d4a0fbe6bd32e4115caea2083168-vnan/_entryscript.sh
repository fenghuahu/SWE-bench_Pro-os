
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
git reset --hard 2f8e98242c6de16cbfb6ebb6bc29cfe404b343cb
git checkout 2f8e98242c6de16cbfb6ebb6bc29cfe404b343cb
git apply -v /workspace/patch.diff
git checkout d06cf09bf0b3d4a0fbe6bd32e4115caea2083168 -- test/test-utils/utilities.ts test/unit-tests/components/views/messages/MPollBody-test.tsx test/unit-tests/components/views/settings/JoinRuleSettings-test.tsx test/unit-tests/components/views/settings/SecureBackupPanel-test.tsx test/unit-tests/utils/pillify-test.tsx test/unit-tests/utils/tooltipify-test.tsx
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh test/unit-tests/vector/platform/WebPlatform-test.ts,test/unit-tests/hooks/useUserDirectory-test.ts,test/unit-tests/utils/UrlUtils-test.ts,test/test-utils/utilities.ts,test/unit-tests/components/views/settings/SecureBackupPanel-test.tsx,test/unit-tests/utils/tooltipify-test.ts,test/unit-tests/utils/pillify-test.tsx,test/unit-tests/components/views/messages/MPollBody-test.tsx,test/unit-tests/components/views/location/LocationPicker-test.ts,test/unit-tests/components/views/polls/pollHistory/PollHistory-test.ts,test/unit-tests/settings/handlers/RoomDeviceSettingsHandler-test.ts,test/CreateCrossSigning-test.ts,test/unit-tests/editor/caret-test.ts,test/unit-tests/components/views/settings/JoinRuleSettings-test.tsx,test/unit-tests/components/views/context_menus/RoomGeneralContextMenu-test.ts,test/unit-tests/utils/tooltipify-test.tsx,test/unit-tests/voice-broadcast/utils/hasRoomLiveVoiceBroadcast-test.ts,test/unit-tests/components/views/toasts/VerificationRequestToast-test.ts,test/unit-tests/utils/pillify-test.ts > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
