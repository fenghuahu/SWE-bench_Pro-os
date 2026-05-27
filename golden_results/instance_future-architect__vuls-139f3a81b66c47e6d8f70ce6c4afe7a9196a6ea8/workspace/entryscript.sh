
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
git reset --hard d1a617cfff042f4b9cd20334f3c693deae3d956b
git checkout d1a617cfff042f4b9cd20334f3c693deae3d956b
git apply -v /workspace/patch.diff
git checkout 139f3a81b66c47e6d8f70ce6c4afe7a9196a6ea8 -- scanner/base_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestParseYumCheckUpdateLinesAmazon,Test_redhatBase_rebootRequired,TestIsRunningKernelSUSE,Test_updatePortStatus/update_match_asterisk,TestParseApkVersion,Test_updatePortStatus/nil_affected_procs,Test_findPortScanSuccessOn/open_empty,Test_redhatBase_rebootRequired/uek_kernel_needs-reboot,TestGetChangelogCache,Test_base_parseGrepProcMap,TestGetCveIDsFromChangelog,Test_redhatBase_parseRpmQfLine,TestParseIfconfig,Test_redhatBase_parseRpmQfLine/permission_denied_will_be_ignored,Test_findPortScanSuccessOn/no_match_address,Test_updatePortStatus/nil_listen_ports,TestParseYumCheckUpdateLine,TestParseSSHKeygen,TestParseCheckRestart,TestSplitIntoBlocks,TestScanUpdatablePackage,TestParseInstalledPackagesLinesRedhat,TestParseChangelog/realvnc-vnc-server,TestParseYumCheckUpdateLines,Test_redhatBase_rebootRequired/uek_kernel_no-reboot,Test_detectScanDest,TestParseNeedsRestarting,Test_detectScanDest/single-addr,Test_redhatBase_rebootRequired/kerne_needs-reboot,Test_debian_parseGetPkgName,TestParsePkgInfo,TestParseSSHConfiguration,TestParseInstalledPackagesLine,Test_base_parseLsOf,TestParseOSRelease,Test_redhatBase_parseDnfModuleList,Test_updatePortStatus/update_match_single_address,TestViaHTTP,TestDecorateCmd,TestParseDockerPs,TestIsRunningKernelRedHatLikeLinux,Test_findPortScanSuccessOn/port_empty,Test_findPortScanSuccessOn/asterisk_match,Test_base_parseGrepProcMap/systemd,TestParseBlock,Test_findPortScanSuccessOn/no_match_port,Test_base_parseLsOf/lsof-duplicate-port,TestParseChangelog/vlc,Test_updatePortStatus/update_multi_packages,TestGetUpdatablePackNames,Test_updatePortStatus,TestParseIp,TestIsAwsInstanceID,Test_findPortScanSuccessOn,Test_redhatBase_parseDnfModuleList/Success,Test_debian_parseGetPkgName/success,TestParsePkgVersion,TestParseChangelog,Test_detectScanDest/asterisk,Test_base_parseLsProcExe,Test_redhatBase_parseRpmQfLine/No_such_file_or_directory_will_be_ignored,TestScanUpdatablePackages,TestParseLxdPs,TestParseApkInfo,TestParseSSHScan,TestParseSystemctlStatus,Test_detectScanDest/dup-addr-port,Test_redhatBase_parseRpmQfLine/valid_line,Test_base_parseLsProcExe/systemd,Test_redhatBase_parseRpmQfLine/is_not_owned_by_any_package,Test_detectScanDest/empty,Test_base_parseLsOf/lsof,TestParseAptCachePolicy,Test_findPortScanSuccessOn/single_match,TestSplitAptCachePolicy,Test_redhatBase_rebootRequired/kerne_no-reboot,Test_detectScanDest/multi-addr,Test_redhatBase_parseRpmQfLine/err,Test_updatePortStatus/update_match_multi_address > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
