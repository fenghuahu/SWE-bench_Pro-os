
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
git reset --hard 9ed5f2cac5be482995b68adaac4620ffb52e95a8
git checkout 9ed5f2cac5be482995b68adaac4620ffb52e95a8
git apply -v /workspace/patch.diff
git checkout 4a72295de7b91faa59d90a5bee91535bbe76755d -- contrib/trivy/parser/parser_test.go scanner/base_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh Test_redhatBase_rebootRequired/kerne_needs-reboot,TestIsRunningKernelSUSE,TestParseYumCheckUpdateLinesAmazon,TestParseOSRelease,Test_debian_parseGetPkgName/success,TestParseInstalledPackagesLinesRedhat,Test_redhatBase_parseRpmQfLine/is_not_owned_by_any_package,TestParseSystemctlStatus,Test_base_parseGrepProcMap,TestDecorateCmd,Test_debian_parseGetPkgName,TestParseLxdPs,Test_findPortScanSuccessOn/no_match_address,TestParseApkVersion,TestParseChangelog/vlc,TestParseIfconfig,TestParseApkInfo,Test_findPortScanSuccessOn/single_match,Test_redhatBase_parseDnfModuleList,TestParse,TestParseAptCachePolicy,Test_findPortScanSuccessOn,Test_findPortScanSuccessOn/no_match_port,TestParseBlock,TestParseYumCheckUpdateLine,Test_redhatBase_parseRpmQfLine/err,Test_base_parseLsProcExe/systemd,Test_redhatBase_rebootRequired/kerne_no-reboot,Test_updatePortStatus/update_match_asterisk,Test_redhatBase_rebootRequired,Test_base_parseLsOf/lsof-duplicate-port,Test_findPortScanSuccessOn/port_empty,TestParseInstalledPackagesLine,Test_base_parseLsProcExe,Test_updatePortStatus/nil_listen_ports,TestParseChangelog/realvnc-vnc-server,Test_detectScanDest/asterisk,Test_redhatBase_rebootRequired/uek_kernel_no-reboot,TestIsRunningKernelRedHatLikeLinux,TestGetCveIDsFromChangelog,TestParseNeedsRestarting,TestViaHTTP,Test_detectScanDest/single-addr,Test_updatePortStatus,Test_updatePortStatus/update_match_multi_address,Test_findPortScanSuccessOn/asterisk_match,Test_redhatBase_parseDnfModuleList/Success,Test_base_parseLsOf/lsof,Test_redhatBase_parseRpmQfLine/No_such_file_or_directory_will_be_ignored,TestParseIp,TestSplitAptCachePolicy,Test_redhatBase_rebootRequired/uek_kernel_needs-reboot,TestParseYumCheckUpdateLines,Test_detectScanDest/multi-addr,TestScanUpdatablePackage,TestIsAwsInstanceID,Test_detectScanDest/dup-addr-port,TestGetUpdatablePackNames,TestGetChangelogCache,Test_detectScanDest,TestParseDockerPs,TestSplitIntoBlocks,TestParseChangelog,Test_base_parseLsOf,TestParseCheckRestart,TestScanUpdatablePackages,Test_updatePortStatus/nil_affected_procs,Test_findPortScanSuccessOn/open_empty,TestParsePkgVersion,TestParsePkgInfo,Test_redhatBase_parseRpmQfLine/valid_line,Test_redhatBase_parseRpmQfLine/permission_denied_will_be_ignored,Test_updatePortStatus/update_multi_packages,Test_base_parseGrepProcMap/systemd,Test_detectScanDest/empty,Test_redhatBase_parseRpmQfLine,Test_updatePortStatus/update_match_single_address > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
