
export DEBIAN_FRONTEND=noninteractive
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
git reset --hard 52ada0340f0ae0869ef1e3b92e1cc4c799b637cf
git checkout 52ada0340f0ae0869ef1e3b92e1cc4c799b637cf
git apply -v /workspace/patch.diff
git checkout f161c10cf7d31abf82e8d64d7a99c9fac5acfa18 -- packages/components/containers/contacts/import/ContactImportModal.test.tsx packages/shared/test/contacts/property.spec.ts
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh packages/components/containers/contacts/import/ContactImportModal.test.tsx,containers/contacts/import/ContactImportModal.test.ts,packages/shared/test/contacts/property.spec.ts > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
