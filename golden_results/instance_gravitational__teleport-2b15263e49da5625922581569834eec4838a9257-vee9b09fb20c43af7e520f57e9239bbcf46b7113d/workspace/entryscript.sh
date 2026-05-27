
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
git reset --hard 189d41a956ebf5b90b6cf5829d60be46c1df992e
git checkout 189d41a956ebf5b90b6cf5829d60be46c1df992e
git apply -v /workspace/patch.diff
git checkout 2b15263e49da5625922581569834eec4838a9257 -- lib/ai/chat_test.go lib/ai/model/tokencount_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh Test_batchReducer_Add/empty,TestChat_PromptTokens/tokenize_our_prompt,TestAsynchronousTokenCounter_TokenCount,TestChat_PromptTokens/empty,TestNodeEmbeddingGeneration,TestKNNRetriever_GetRelevant,Test_batchReducer_Add/many_elements,TestChat_PromptTokens/system_and_user_messages,TestAsynchronousTokenCounter_TokenCount/empty_count,TestAsynchronousTokenCounter_TokenCount/only_completion_start,TestKNNRetriever_Insert,TestChat_Complete,TestChat_Complete/command_completion,Test_batchReducer_Add/propagate_error,TestAsynchronousTokenCounter_Finished,TestAsynchronousTokenCounter_TokenCount/completion_start_and_end,Test_batchReducer_Add/one_element,TestAsynchronousTokenCounter_TokenCount/only_completion_add,TestChat_PromptTokens,TestChat_Complete/text_completion,TestChat_PromptTokens/only_system_message,Test_batchReducer_Add,TestKNNRetriever_Remove,TestSimpleRetriever_GetRelevant,TestMarshallUnmarshallEmbedding > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
