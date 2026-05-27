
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
git reset --hard 396812cebff3ebfd075bbed04acefc65e787a537
git checkout 396812cebff3ebfd075bbed04acefc65e787a537
git apply -v /workspace/patch.diff
git checkout ba6c4a135412c4296dd5551bd94042f0dc024504 -- lib/service/service_test.go lib/service/state_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestMonitor/ok_event_remains_in_recovering_state_because_not_enough_time_passed,TestProcessStateGetState/multiple_components,_one_is_recovering,TestProcessStateGetState/multiple_components,_one_is_degraded,TestMonitor/ok_event_in_new_component_causes_overall_OK_state,TestMonitor/ok_event_after_enough_time_causes_OK_state,TestMonitor,TestProcessStateGetState/one_component_in_stateOK,TestMonitor/ok_event_in_one_component_keeps_overall_status_degraded_due_to_other_component,TestMonitor/degraded_event_in_a_new_component_causes_degraded_state,TestMonitor/degraded_event_causes_degraded_state,TestProcessStateGetState/multiple_components,_one_is_starting,TestProcessStateGetState/no_components,TestMonitor/ok_event_in_new_component_causes_overall_recovering_state,TestProcessStateGetState/multiple_components_in_stateOK,TestProcessStateGetState,TestMonitor/ok_event_causes_recovering_state > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
