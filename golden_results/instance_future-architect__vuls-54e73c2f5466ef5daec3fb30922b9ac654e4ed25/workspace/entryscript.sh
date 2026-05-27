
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
git reset --hard 2d075079f112658b02e67b409958d5872477aad6
git checkout 2d075079f112658b02e67b409958d5872477aad6
git apply -v /workspace/patch.diff
git checkout 54e73c2f5466ef5daec3fb30922b9ac654e4ed25 -- models/scanresults_test.go models/vulninfos_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestVulnInfo_AttackVector/3.0:N,TestFindByBinName,TestMaxCvss2Scores,TestVulnInfo_AttackVector/3.1:N,TestVulnInfos_FilterByCvssOver/over_high,TestSourceLinks,TestLibraryScanners_Find/miss,TestDistroAdvisories_AppendIfMissing/append,TestVulnInfos_FilterIgnoreCves,TestSummaries,Test_parseListenPorts/normal,TestVulnInfos_FilterUnfixed,TestLibraryScanners_Find/multi_file,TestVulnInfo_AttackVector/2.0:L,TestCvss3Scores,TestPackage_FormatVersionFromTo/fixed,TestMaxCvss3Scores,TestExcept,TestVulnInfos_FilterIgnorePkgs/filter_pkgs_2,TestCountGroupBySeverity,TestCvss2Scores,TestFormatMaxCvssScore,TestVulnInfos_FilterIgnorePkgs,Test_IsRaspbianPackage/verRegExp,TestVulnInfos_FilterByCvssOver/over_7.0,TestDistroAdvisories_AppendIfMissing/duplicate_no_append,TestPackage_FormatVersionFromTo/nfy3,Test_IsRaspbianPackage/debianPackage,Test_IsRaspbianPackage/nameList,TestAddBinaryName,Test_parseListenPorts/ipv6_loopback,TestIsDisplayUpdatableNum,TestTitles,TestPackage_FormatVersionFromTo/nfy2,Test_parseListenPorts/asterisk,TestVulnInfo_AttackVector/2.0:A,TestVulnInfos_FilterUnfixed/filter_ok,Test_parseListenPorts,TestAppendIfMissing,TestMergeNewVersion,TestMerge,TestVulnInfo_AttackVector,Test_parseListenPorts/empty,TestVulnInfos_FilterByCvssOver,TestVulnInfos_FilterIgnorePkgs/filter_pkgs_3,TestPackage_FormatVersionFromTo/nfy,TestStorePackageStatuses,TestVulnInfo_AttackVector/2.0:N,TestVulnInfos_FilterIgnorePkgs/filter_pkgs_1,TestPackage_FormatVersionFromTo,Test_IsRaspbianPackage,TestVulnInfos_FilterIgnoreCves/filter_ignored,TestLibraryScanners_Find,TestLibraryScanners_Find/single_file,TestSortByConfident,Test_IsRaspbianPackage/nameRegExp,TestPackage_FormatVersionFromTo/nfy#01,TestToSortedSlice,TestSortPackageStatues,TestMaxCvssScores,TestDistroAdvisories_AppendIfMissing > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
