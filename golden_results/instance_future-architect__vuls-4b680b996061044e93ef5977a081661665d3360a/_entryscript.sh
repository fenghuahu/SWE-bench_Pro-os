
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
git reset --hard 8a8ab8cb18161244ee6f078b43a89b3588d99a4d
git checkout 8a8ab8cb18161244ee6f078b43a89b3588d99a4d
git apply -v /workspace/patch.diff
git checkout 4b680b996061044e93ef5977a081661665d3360a -- models/scanresults_test.go scan/freebsd_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestParseIp,TestSplitAptCachePolicy,TestIsRunningKernelRedHatLikeLinux,TestDecorateCmd,TestParseDockerPs,TestParsePkgVersion,TestParseChangelog/realvnc-vnc-server,TestGetCveIDsFromChangelog,TestParseApkInfo,TestParseLxdPs,TestIsDisplayUpdatableNum,TestScanUpdatablePackages,TestIsRunningKernelSUSE,Test_base_parseLsProcExe,TestGetChangelogCache,Test_base_parseLsOf,TestParseAptCachePolicy,TestParseBlock,TestParseInstalledPackagesLinesRedhat,Test_base_parseLsOf/lsof,TestParseSystemctlStatus,TestParseChangelog,TestParseYumCheckUpdateLinesAmazon,TestParseCheckRestart,TestParseApkVersion,TestParseIfconfig,TestParseNeedsRestarting,TestViaHTTP,TestParsePkgInfo,Test_debian_parseGetPkgName/success,TestParseOSRelease,Test_base_parseGrepProcMap,TestParseScanedPackagesLineRedhat,TestGetUpdatablePackNames,Test_base_parseGrepProcMap/systemd,TestParseChangelog/vlc,Test_base_parseLsProcExe/systemd,TestIsAwsInstanceID,TestParseYumCheckUpdateLines,TestScanUpdatablePackage,Test_debian_parseGetPkgName,TestSplitIntoBlocks,TestParseYumCheckUpdateLine > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
