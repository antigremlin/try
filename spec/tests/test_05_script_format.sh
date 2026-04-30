# Script output format compliance tests
# Spec: command_line.md (Script Output Format section)

section "script-format"

# Test: clone script format
output=$(try_run --path="$TEST_TRIES" exec clone https://github.com/user/repo 2>&1)

# Should have warning header
if grep -q "^#" <<< "$(sed -n '1p' <<< "$output")"; then
    pass
else
    fail "clone script should start with comment" "# comment" "$(sed -n '1p' <<< "$output")" "command_line.md#script-output-format"
fi

# Should have git clone command
if grep -q "git clone 'https://github.com/user/repo'" <<< "$output"; then
    pass
else
    fail "clone script should have git clone with URL" "git clone 'url'" "$output" "command_line.md#clone"
fi

# Should chain commands with && \
if grep -q "&& \\\\" <<< "$output"; then
    pass
else
    fail "commands should chain with && \\\\" "found && \\\\" "$output" "command_line.md#script-output-format"
fi

# cd should be on its own line with 2-space indent
if grep -q "^  cd '" <<< "$output"; then
    pass
else
    fail "cd should be on its own line with 2-space indent" "line starting with '  cd'" "$output" "command_line.md#script-output-format"
fi

# Test: cd script format (select existing directory)
output=$(try_run --path="$TEST_TRIES" --and-keys=$'\r' exec 2>/dev/null)

# Should touch the directory
if grep -q "touch '" <<< "$output"; then
    pass
else
    fail "cd script should touch directory" "touch command" "$output" "command_line.md#cd"
fi

# Should cd to directory
if grep -q "cd '$TEST_TRIES/" <<< "$output"; then
    pass
else
    fail "cd script should cd to tries path" "cd to test path" "$output" "command_line.md#cd"
fi
