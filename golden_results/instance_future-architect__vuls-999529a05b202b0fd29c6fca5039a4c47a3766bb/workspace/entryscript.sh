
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
git reset --hard 847d820af7fb48131086afe43f79ce79f61122c7
git checkout 847d820af7fb48131086afe43f79ce79f61122c7
git apply -v /workspace/patch.diff
git checkout 999529a05b202b0fd29c6fca5039a4c47a3766bb -- scanner/scanner_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestSplitIntoBlocks,Test_findPortScanSuccessOn/port_empty,Test_updatePortStatus/nil_listen_ports,TestParseIfconfig,TestParseYumCheckUpdateLinesAmazon,TestParsePkgVersion,Test_findPortScanSuccessOn,Test_redhatBase_rebootRequired/kerne_no-reboot,Test_redhatBase_rebootRequired/kerne_needs-reboot,Test_base_parseGrepProcMap,Test_findPortScanSuccessOn/open_empty,TestParseBlock,Test_updatePortStatus,TestParseCheckRestart,Test_updatePortStatus/nil_affected_procs,TestParseLxdPs,TestDecorateCmd,Test_detectScanDest/empty,Test_redhatBase_parseRpmQfLine/valid_line,Test_findPortScanSuccessOn/single_match,TestSplitAptCachePolicy,TestParseSSHScan,TestScanUpdatablePackage,TestParseDockerPs,Test_redhatBase_parseDnfModuleList,TestParsePkgInfo,Test_detectScanDest/asterisk,Test_debian_parseGetPkgName,Test_redhatBase_parseRpmQfLine/err,TestGetChangelogCache,Test_findPortScanSuccessOn/asterisk_match,TestParseChangelog/vlc,TestParseAptCachePolicy,TestParseYumCheckUpdateLines,TestParseNeedsRestarting,TestGetUpdatablePackNames,TestScanUpdatablePackages,TestParseApkVersion,TestIsRunningKernelRedHatLikeLinux,TestIsRunningKernelSUSE,TestParseChangelog/realvnc-vnc-server,TestParseSSHKeygen,Test_detectScanDest/dup-addr-port,Test_base_parseLsOf,Test_redhatBase_parseRpmQfLine/No_such_file_or_directory_will_be_ignored,Test_base_parseLsProcExe,Test_updatePortStatus/update_match_multi_address,TestParseOSRelease,Test_findPortScanSuccessOn/no_match_address,TestParseApkInfo,Test_findPortScanSuccessOn/no_match_port,TestParseSSHConfiguration,Test_updatePortStatus/update_match_single_address,TestParseIp,Test_redhatBase_rebootRequired/uek_kernel_needs-reboot,Test_redhatBase_parseDnfModuleList/Success,TestParseInstalledPackagesLine,TestGetCveIDsFromChangelog,Test_redhatBase_rebootRequired/uek_kernel_no-reboot,Test_updatePortStatus/update_multi_packages,Test_redhatBase_parseRpmQfLine/permission_denied_will_be_ignored,Test_updatePortStatus/update_match_asterisk,Test_base_parseLsProcExe/systemd,Test_redhatBase_rebootRequired,TestParseSystemctlStatus,Test_redhatBase_parseRpmQfLine/is_not_owned_by_any_package,TestParseInstalledPackagesLinesRedhat,TestIsAwsInstanceID,Test_base_parseLsOf/lsof-duplicate-port,Test_base_parseLsOf/lsof,TestParseChangelog,Test_base_parseGrepProcMap/systemd,Test_detectScanDest/multi-addr,Test_debian_parseGetPkgName/success,TestParseYumCheckUpdateLine,Test_detectScanDest/single-addr,Test_redhatBase_parseRpmQfLine,Test_detectScanDest,TestViaHTTP > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
