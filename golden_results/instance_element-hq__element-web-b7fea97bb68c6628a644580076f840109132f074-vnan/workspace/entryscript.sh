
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
git reset --hard 90801eb38bd0bcca067c02ccc7434b6b9309c03c
git checkout 90801eb38bd0bcca067c02ccc7434b6b9309c03c
git apply -v /workspace/patch.diff
git checkout b7fea97bb68c6628a644580076f840109132f074 -- test/unit-tests/components/views/settings/encryption/__snapshots__/ChangeRecoveryKey-test.tsx.snap test/unit-tests/components/views/settings/encryption/__snapshots__/ResetIdentityPanel-test.tsx.snap test/unit-tests/components/views/settings/tabs/user/__snapshots__/EncryptionUserSettingsTab-test.tsx.snap
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh test/unit-tests/MatrixClientPeg-test.ts,test/unit-tests/utils/i18n-helpers-test.ts,test/unit-tests/components/structures/FilePanel-test.ts,test/unit-tests/components/views/auth/AuthHeaderLogo-test.ts,test/unit-tests/components/views/settings/encryption/ResetIdentityPanel-test.ts,test/unit-tests/components/views/dialogs/ShareDialog-test.ts,test/unit-tests/stores/room-list/utils/roomMute-test.ts,test/unit-tests/components/views/settings/tabs/user/__snapshots__/EncryptionUserSettingsTab-test.tsx.snap,test/unit-tests/components/views/settings/encryption/__snapshots__/ResetIdentityPanel-test.tsx.snap,test/unit-tests/components/structures/RoomView-test.ts,test/unit-tests/components/views/messages/MImageBody-test.ts,test/unit-tests/components/views/settings/encryption/ChangeRecoveryKey-test.ts,test/unit-tests/Image-test.ts,test/unit-tests/utils/dm/findDMForUser-test.ts,test/unit-tests/components/views/dialogs/RoomSettingsDialog-test.ts,test/unit-tests/components/views/settings/encryption/__snapshots__/ChangeRecoveryKey-test.tsx.snap,test/unit-tests/components/views/rooms/memberlist/MemberTileView-test.ts,test/unit-tests/SlashCommands-test.ts,test/unit-tests/components/views/settings/ThemeChoicePanel-test.ts,test/unit-tests/components/structures/TabbedView-test.ts,test/unit-tests/components/structures/ThreadView-test.ts,test/unit-tests/components/views/settings/tabs/user/EncryptionUserSettingsTab-test.ts,test/unit-tests/utils/local-room-test.ts,test/unit-tests/settings/SettingsStore-test.ts,test/unit-tests/components/views/rooms/RoomHeader/RoomHeader-test.ts,test/unit-tests/UserActivity-test.ts,test/unit-tests/components/views/rooms/RoomHeader/CallGuestLinkButton-test.ts > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
