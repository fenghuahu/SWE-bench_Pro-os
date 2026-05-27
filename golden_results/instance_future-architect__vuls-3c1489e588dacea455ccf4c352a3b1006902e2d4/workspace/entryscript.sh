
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
git reset --hard e4f1e03f6234bbe88564bdfc2d23f120db3c67a6
git checkout e4f1e03f6234bbe88564bdfc2d23f120db3c67a6
git apply -v /workspace/patch.diff
git checkout 3c1489e588dacea455ccf4c352a3b1006902e2d4 -- models/scanresults_test.go models/vulninfos_test.go report/syslog_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestLibraryScanners_Find/miss,Test_parseListenPorts/asterisk,Test_IsRaspbianPackage/nameRegExp,Test_parseListenPorts/ipv6_loopback,TestVulnInfo_AttackVector/2.0:A,TestFilterIgnoreCveIDsContainer,TestFilterIgnorePkgsContainer,TestExcept,TestPackage_FormatVersionFromTo/nfy,TestLibraryScanners_Find,TestVulnInfo_AttackVector/2.0:N,TestPackage_FormatVersionFromTo/nfy3,TestSummaries,TestFilterUnfixed,TestMaxCvss3Scores,Test_IsRaspbianPackage,TestPackage_FormatVersionFromTo,TestVulnInfo_AttackVector,TestSortPackageStatues,TestPackage_FormatVersionFromTo/nfy2,TestCvss2Scores,TestCountGroupBySeverity,TestFilterIgnoreCveIDs,TestFindByBinName,TestTitles,Test_IsRaspbianPackage/debianPackage,TestFilterByCvssOver,TestSortByConfident,Test_parseListenPorts,TestMaxCvssScores,TestVulnInfo_AttackVector/3.1:N,TestAppendIfMissing,TestMaxCvss2Scores,TestFilterIgnorePkgs,TestDistroAdvisories_AppendIfMissing/duplicate_no_append,TestAddBinaryName,Test_IsRaspbianPackage/verRegExp,TestMergeNewVersion,TestLibraryScanners_Find/single_file,Test_IsRaspbianPackage/nameList,TestIsDisplayUpdatableNum,TestFormatMaxCvssScore,TestVulnInfo_AttackVector/3.0:N,TestCvss3Scores,Test_parseListenPorts/empty,TestDistroAdvisories_AppendIfMissing/append,TestPackage_FormatVersionFromTo/fixed,TestSourceLinks,Test_parseListenPorts/normal,TestDistroAdvisories_AppendIfMissing,TestLibraryScanners_Find/multi_file,TestPackage_FormatVersionFromTo/nfy#01,TestMerge,TestToSortedSlice,TestStorePackageStatuses,TestVulnInfo_AttackVector/2.0:L > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
