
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
git reset --hard 97f6431d60ff5e3f9168948a306036402c316fa1
git checkout 97f6431d60ff5e3f9168948a306036402c316fa1
git apply -v /workspace/patch.diff
git checkout 53a9b6447bd7e6110ee4a63e2ec0322c250f08d1 -- test/utils/MessageDiffUtils-test.tsx test/utils/__snapshots__/MessageDiffUtils-test.tsx.snap
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh test/components/structures/MessagePanel-test.ts,test/stores/MemberListStore-test.ts,test/components/views/messages/TextualBody-test.ts,test/components/structures/auth/Login-test.ts,test/utils/__snapshots__/MessageDiffUtils-test.tsx.snap,test/KeyBindingsManager-test.ts,test/voice-broadcast/utils/pauseNonLiveBroadcastFromOtherRoom-test.ts,test/components/views/settings/AddPrivilegedUsers-test.ts,test/components/views/dialogs/DevtoolsDialog-test.ts,test/utils/maps-test.ts,test/settings/watchers/ThemeWatcher-test.ts,test/components/views/messages/MessageEvent-test.ts,test/utils/beacon/geolocation-test.ts,test/components/views/location/Map-test.ts,test/SlashCommands-test.ts,test/components/views/elements/ReplyChain-test.ts,test/components/views/dialogs/InviteDialog-test.ts,test/components/views/beacon/BeaconViewDialog-test.ts,test/events/RelationsHelper-test.ts,test/events/location/getShareableLocationEvent-test.ts,test/components/views/elements/EventListSummary-test.ts,test/components/views/settings/devices/LoginWithQRFlow-test.ts,test/components/views/spaces/SpaceTreeLevel-test.ts,test/editor/history-test.ts,test/components/views/avatars/BaseAvatar-test.ts,test/linkify-matrix-test.ts,test/utils/MessageDiffUtils-test.tsx,test/PosthogAnalytics-test.ts,test/utils/device/clientInformation-test.ts,test/components/views/rooms/RoomPreviewBar-test.ts,test/Markdown-test.ts,test/components/views/right_panel/PinnedMessagesCard-test.ts,test/components/views/settings/devices/LoginWithQR-test.ts,test/utils/MessageDiffUtils-test.ts,test/components/views/settings/discovery/EmailAddresses-test.ts,test/modules/ProxiedModuleApi-test.ts > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
