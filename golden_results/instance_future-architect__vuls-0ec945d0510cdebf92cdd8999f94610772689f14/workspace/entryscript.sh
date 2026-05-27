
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
git reset --hard d3bf2a6f26e8e549c0732c26fdcc82725d3c6633
git checkout d3bf2a6f26e8e549c0732c26fdcc82725d3c6633
git apply -v /workspace/patch.diff
git checkout 0ec945d0510cdebf92cdd8999f94610772689f14 -- scanner/redhatbase_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh Test_redhatBase_parseInstalledPackagesLine/not_standard_rpm_style_source_package,Test_redhatBase_parseInstalledPackagesLine/release_is_empty,Test_redhatBase_parseInstalledPackagesLine/not_standard_rpm_style_source_package_2,Test_redhatBase_parseInstalledPackagesLine,Test_redhatBase_parseInstalledPackagesLine/not_standard_rpm_style_source_package_3,Test_redhatBase_parseInstalledPackagesLine/release_is_empty_2 > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
