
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
git reset --hard 5af1a227339e46c7abf3f2815e4c636a0c01098e
git checkout 5af1a227339e46c7abf3f2815e4c636a0c01098e
git apply -v /workspace/patch.diff
git checkout e1fab805afcfc92a2a615371d0ec1e667503c254 -- gost/debian_test.go gost/ubuntu_test.go models/packages_test.go scanner/debian_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestDebian_Supported,TestNewCveContentType,TestRemoveRaspbianPackFromResult,TestMerge,Test_debian_parseInstalledPackages,TestFormatMaxCvssScore,TestDebian_ConvertToModel,TestIsDisplayUpdatableNum,TestDebian_detect,TestSortByConfident,TestLibraryScanners_Find,TestToSortedSlice,TestMaxCvssScores,TestStorePackageStatuses,Test_NewPortStat,TestVulnInfos_FilterIgnoreCves,TestSortPackageStatues,TestVulnInfo_PatchStatus,TestVulnInfos_FilterByConfidenceOver,TestCvss2Scores,TestFindByBinName,Test_IsRaspbianPackage,TestUbuntu_Supported,TestDebian_CompareSeverity,Test_detect,TestVulnInfos_FilterIgnorePkgs,TestUbuntuConvertToModel,TestPackage_FormatVersionFromTo,TestTitles,TestSourceLinks,TestAppendIfMissing,TestIsKernelSourcePackage,TestSummaries,TestMaxCvss2Scores,TestVulnInfos_FilterByCvssOver,TestScanResult_Sort,TestCvss3Scores,TestExcept,TestDistroAdvisories_AppendIfMissing,TestVulnInfos_FilterUnfixed,TestAddBinaryName,TestGetCveContentTypes,TestCveContents_Sort,TestVulnInfo_AttackVector,TestParseCwe,TestRenameKernelSourcePackageName,TestMaxCvss3Scores,TestMergeNewVersion,TestCountGroupBySeverity > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
