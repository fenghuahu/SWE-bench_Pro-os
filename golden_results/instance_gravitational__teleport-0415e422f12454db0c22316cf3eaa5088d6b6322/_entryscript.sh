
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
git reset --hard 8ee8122b10b3a0a53cb369503ed64d25a6ad1f34
git checkout 8ee8122b10b3a0a53cb369503ed64d25a6ad1f34
git apply -v /workspace/patch.diff
git checkout 0415e422f12454db0c22316cf3eaa5088d6b6322 -- lib/auth/auth_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestUpsertServer/auth,TestMFADeviceManagement/add_a_U2F_device,TestUpsertServer,TestMFADeviceManagement/add_initial_TOTP_device,TestMFADeviceManagement/fail_TOTP_auth_challenge,TestMiddlewareGetUser/local_system_role,TestRemoteClusterStatus,TestMiddlewareGetUser/local_user_no_teleport_cluster_in_cert_subject,TestMFADeviceManagement,TestMFADeviceManagement/delete_last_U2F_device_by_ID,TestMiddlewareGetUser,TestU2FSignChallengeCompat,TestMiddlewareGetUser/no_client_cert,TestU2FSignChallengeCompat/new_client,_old_server,TestMiddlewareGetUser/remote_system_role,TestMFADeviceManagement/fail_a_U2F_auth_challenge,TestMFADeviceManagement/fail_a_TOTP_registration_challenge,TestMFADeviceManagement/fail_a_TOTP_auth_challenge,TestMiddlewareGetUser/remote_user,TestMiddlewareGetUser/local_user,TestMFADeviceManagement/fail_a_U2F_registration_challenge,TestMFADeviceManagement/delete_TOTP_device_by_name,TestMigrateMFADevices,TestUpsertServer/node,TestUpsertServer/unknown,TestU2FSignChallengeCompat/old_client,_new_server,TestMFADeviceManagement/fail_to_delete_an_unknown_device,TestUpsertServer/proxy,TestMiddlewareGetUser/remote_user_no_teleport_cluster_in_cert_subject,TestMFADeviceManagement/fail_U2F_auth_challenge > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
