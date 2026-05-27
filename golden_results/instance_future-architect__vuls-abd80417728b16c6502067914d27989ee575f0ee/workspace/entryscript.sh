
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
git reset --hard 847c6438e7604bf45a6a4efda0925f41b4f14d7f
git checkout 847c6438e7604bf45a6a4efda0925f41b4f14d7f
git apply -v /workspace/patch.diff
git checkout abd80417728b16c6502067914d27989ee575f0ee -- scan/redhatbase_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh Test_redhatBase_parseRpmQfLine,TestParseChangelog/vlc,Test_redhatBase_parseRpmQfLine/is_not_owned_by_any_package,TestIsAwsInstanceID,Test_matchListenPorts/open_empty,Test_detectScanDest/asterisk,TestParseInstalledPackagesLine,Test_base_parseGrepProcMap,TestViaHTTP,Test_updatePortStatus/nil_affected_procs,Test_matchListenPorts/no_match_port,TestParsePkgInfo,TestScanUpdatablePackage,Test_updatePortStatus,Test_updatePortStatus/update_multi_packages,TestParseAptCachePolicy,TestIsRunningKernelSUSE,Test_matchListenPorts,Test_base_parseLsOf,TestParseApkVersion,Test_updatePortStatus/update_match_asterisk,TestIsRunningKernelRedHatLikeLinux,TestSplitAptCachePolicy,TestParseChangelog/realvnc-vnc-server,TestGetUpdatablePackNames,Test_matchListenPorts/port_empty,TestParseCheckRestart,TestParseIfconfig,Test_debian_parseGetPkgName/success,Test_base_parseLsProcExe/systemd,TestParseYumCheckUpdateLine,Test_detectScanDest/single-addr,Test_detectScanDest/dup-addr-port,Test_base_parseGrepProcMap/systemd,TestParseChangelog,TestParseLxdPs,TestGetCveIDsFromChangelog,Test_debian_parseGetPkgName,TestParseDockerPs,TestParseApkInfo,Test_base_parseLsOf/lsof-duplicate-port,TestParsePkgVersion,TestParseInstalledPackagesLinesRedhat,Test_redhatBase_parseRpmQfLine/permission_denied_will_be_ignored,Test_base_parseLsOf/lsof,TestParseNeedsRestarting,TestParseSystemctlStatus,Test_detectScanDest,Test_updatePortStatus/update_match_multi_address,TestGetChangelogCache,Test_redhatBase_parseRpmQfLine/No_such_file_or_directory_will_be_ignored,Test_matchListenPorts/single_match,TestParseIp,TestScanUpdatablePackages,Test_detectScanDest/multi-addr,Test_updatePortStatus/nil_listen_ports,Test_matchListenPorts/no_match_address,TestParseYumCheckUpdateLinesAmazon,Test_redhatBase_parseDnfModuleList,Test_base_parseLsProcExe,Test_redhatBase_parseDnfModuleList/Success,Test_detectScanDest/empty,TestDecorateCmd,Test_redhatBase_parseRpmQfLine/valid_line,TestParseOSRelease,Test_redhatBase_parseRpmQfLine/err,TestSplitIntoBlocks,Test_matchListenPorts/asterisk_match,TestParseYumCheckUpdateLines,Test_updatePortStatus/update_match_single_address,TestParseBlock > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
