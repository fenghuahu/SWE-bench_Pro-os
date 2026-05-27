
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
git reset --hard 6fca8d97c145fbe50a247dd222947a240639fd50
git checkout 6fca8d97c145fbe50a247dd222947a240639fd50
git apply -v /workspace/patch.diff
git checkout bff6b7552370b55ff76d474860eead4ab5de785a -- scanner/redhatbase_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh Test_redhatBase_parseUpdatablePacksLines/amazon,Test_redhatBase_parseUpdatablePacksLine,Test_redhatBase_parseUpdatablePacksLine/centos_7.0:_"shadow-utils"_"2"_"4.1.5.1_24.el7"_"rhui-REGION-rhel-server-releases",Test_redhatBase_parseUpdatablePacksLines,Test_redhatBase_parseUpdatablePacksLines/centos,Test_redhatBase_parseUpdatablePacksLine/amazon_2023:_Is_this_ok_[y/N]:_"dnf"_"0"_"4.14.0"_"1.amzn2023.0.6"_"amazonlinux",Test_redhatBase_parseUpdatablePacksLine/centos_7.0:_"zlib"_"0"_"1.2.7"_"17.el7"_"rhui-REGION-rhel-server-releases" > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
