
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
git reset --hard 61c39637f2f3809e1b5dad05f0c57c799dce1587
git checkout 61c39637f2f3809e1b5dad05f0c57c799dce1587
git apply -v /workspace/patch.diff
git checkout e4728e388120b311c4ed469e4f942e0347a2689b -- gost/debian_test.go models/vulninfos_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestDebian_detect,TestDebian_Supported,TestUbuntu_Supported,TestDebian_isKernelSourcePackage,TestParseCwe,TestUbuntuConvertToModel,Test_detect,TestCvss3Scores,TestDebian_CompareSeverity,TestUbuntu_isKernelSourcePackage,TestDebian_ConvertToModel > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
