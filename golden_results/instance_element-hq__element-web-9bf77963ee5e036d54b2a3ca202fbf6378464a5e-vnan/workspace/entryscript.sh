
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
git reset --hard ba171f1fe5814a1b9ee88f792afaf05ce5aa507b
git checkout ba171f1fe5814a1b9ee88f792afaf05ce5aa507b
git apply -v /workspace/patch.diff
git checkout 9bf77963ee5e036d54b2a3ca202fbf6378464a5e -- test/components/views/settings/devices/DeviceDetails-test.tsx test/components/views/settings/devices/__snapshots__/CurrentDeviceSection-test.tsx.snap test/components/views/settings/devices/__snapshots__/DeviceDetails-test.tsx.snap
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh test/components/views/dialogs/ExportDialog-test.ts,test/components/views/settings/devices/CurrentDeviceSection-test.ts,test/components/views/settings/SettingsFieldset-test.ts,test/ContentMessages-test.ts,test/components/views/settings/devices/DeviceDetails-test.ts,test/components/views/settings/devices/__snapshots__/DeviceDetails-test.tsx.snap,test/components/views/settings/devices/DeviceDetails-test.tsx,test/components/views/settings/devices/__snapshots__/CurrentDeviceSection-test.tsx.snap,test/editor/serialize-test.ts,test/stores/RoomViewStore-test.ts,test/components/views/settings/DevicesPanel-test.ts,test/events/location/getShareableLocationEvent-test.ts,test/utils/beacon/bounds-test.ts,test/components/views/dialogs/SpotlightDialog-test.ts,test/components/views/elements/InteractiveTooltip-test.ts,test/utils/iterables-test.ts > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
