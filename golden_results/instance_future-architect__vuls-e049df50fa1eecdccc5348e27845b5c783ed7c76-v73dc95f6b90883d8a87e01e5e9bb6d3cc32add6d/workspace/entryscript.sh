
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
git reset --hard dce837950529084d34c6815fa66e59a4f68fa8e4
git checkout dce837950529084d34c6815fa66e59a4f68fa8e4
git apply -v /workspace/patch.diff
git checkout e049df50fa1eecdccc5348e27845b5c783ed7c76 -- models/scanresults_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestCveContents_PatchURLs,TestCveContents_UniqCweIDs,TestNewCveContentType,TestFormatMaxCvssScore,TestCveContents_SSVC,TestToSortedSlice,TestCveContents_Except,TestVulnInfos_FilterByCvssOver,TestRenameKernelSourcePackageName,Test_IsRaspbianPackage,TestAppendIfMissing,TestCveContents_Cpes,TestRemoveRaspbianPackFromResult,TestSourceLinks,TestIsDisplayUpdatableNum,TestMergeNewVersion,TestVulnInfos_FilterIgnoreCves,Test_NewPortStat,TestVulnInfos_FilterIgnorePkgs,TestScanResult_Sort,TestAddBinaryName,TestCvss3Scores,TestVulnInfo_Cvss40Scores,TestVulnInfos_FilterByConfidenceOver,TestIsKernelSourcePackage,TestVulnInfos_FilterUnfixed,TestFindByBinName,TestTitles,TestCveContents_CweIDs,TestCveContents_Sort,TestCveContent_Empty,TestCveContentTypes_Except,TestMaxCvssScores,TestCvss2Scores,TestSummaries,TestSortByConfident,TestVulnInfo_AttackVector,TestGetCveContentTypes,TestMaxCvss3Scores,TestVulnInfo_PatchStatus,TestMerge,TestMaxCvss2Scores,TestCveContents_References,TestSortPackageStatues,TestStorePackageStatuses,TestCountGroupBySeverity,TestLibraryScanners_Find,TestDistroAdvisories_AppendIfMissing,TestVulnInfo_MaxCvss40Score,TestPackage_FormatVersionFromTo > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
