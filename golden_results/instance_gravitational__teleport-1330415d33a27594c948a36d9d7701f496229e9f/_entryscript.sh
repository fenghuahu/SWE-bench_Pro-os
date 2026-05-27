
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
git reset --hard bb69574e02bd62e5ccd3cebb25e1c992641afb2a
git checkout bb69574e02bd62e5ccd3cebb25e1c992641afb2a
git apply -v /workspace/patch.diff
git checkout 1330415d33a27594c948a36d9d7701f496229e9f -- lib/utils/parse/parse_test.go
# run test and save stdout and stderr to separate files
bash /workspace/run_script.sh TestMatch/bad_regexp,TestInterpolate/mapped_traits,TestVariable/internal_with_spaces_removed,TestMatch/unknown_function,TestInterpolate/error_in_mapping_traits,TestMatchers/regexp_matcher_positive,TestMatch,TestVariable/no_curly_bracket_suffix,TestMatchers/regexp_matcher_negative,TestMatch/wildcard,TestMatch/unsupported_namespace,TestMatch/no_curly_bracket_prefix,TestMatch/unsupported_variable_syntax,TestMatch/raw_regexp,TestMatch/regexp.not_match_call,TestVariable/variable_with_local_function,TestMatch/string_literal,TestMatch/unknown_namespace,TestVariable/external_with_no_brackets,TestVariable/too_many_levels_of_nesting_in_the_variable,TestVariable,TestInterpolate/missed_traits,TestVariable/valid_with_brackets,TestInterpolate/literal_expression,TestVariable/regexp_function_call_not_allowed,TestVariable/invalid_dot_syntax,TestVariable/string_literal,TestInterpolate/mapped_traits_with_email.local,TestVariable/internal_with_no_brackets,TestVariable/invalid_variable_syntax,TestMatch/regexp.match_call,TestVariable/variable_with_prefix_and_suffix,TestMatchers/prefix/suffix_matcher_positive,TestInterpolate,TestInterpolate/traits_with_prefix_and_suffix,TestMatch/no_curly_bracket_suffix,TestMatchers/not_matcher,TestVariable/invalid_syntax,TestMatchers/prefix/suffix_matcher_negative,TestVariable/no_curly_bracket_prefix,TestMatchers,TestVariable/empty_variable > /workspace/stdout.log 2> /workspace/stderr.log
# run parsing script
python /workspace/parser.py /workspace/stdout.log /workspace/stderr.log /workspace/output.json
