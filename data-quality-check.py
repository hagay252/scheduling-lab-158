import subprocess, json, sys

SCHEMA = json.dumps({
    "type": "object",
    "properties": {
        "passed": {"type": "boolean",
                   "description": "true only if ZERO issues were found; false if any issue was found"},
        "issues": {"type": "array", "items": {"type": "string"}},
    },
    "required": ["passed", "issues"],
})

result = subprocess.run(
    ["claude", "-p",
     "Check data/orders.csv for three issues: rows with a null or blank customer_id, "
     "rows with a negative amount, and rows with an order_date in the future. "
     "Report each issue found with a count. "
     "Set passed to true only if you found zero issues.",
     "--allowedTools", "Read,Bash(python *)",
     "--permission-mode", "dontAsk",
     "--max-turns", "8",
     "--model", "sonnet",
     "--output-format", "json", "--json-schema", SCHEMA],
    capture_output=True, text=True,
    timeout=600,
)

verdict = json.loads(result.stdout)["structured_output"]
if not verdict["passed"]:
    print("Data-quality check FAILED:")
    for issue in verdict["issues"]:
        print(" -", issue)
    sys.exit(1)
print("Data quality OK")
