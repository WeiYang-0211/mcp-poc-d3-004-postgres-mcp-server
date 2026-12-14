# postgres-mcp-server: "read-only" SELECT tool allows file read/write functions

- **Product:** postgres-mcp-server — <https://github.com/mukul975/postgres-mcp-server>
- **Affected:** 1.0.0, commit `00904ca42bf8f18fce2e2108e641bc4854f056fb`
- **Class:** Improper Authorization (CWE-89, CWE-863)
- **Suggested CVSS 3.1:** `AV:N/AC:L/PR:H/UI:N/S:U/C:H/I:H/A:N` (6.6)
- **Status:** no public advisory yet
- **Runnable PoC:** [poc.py](poc.py) ([output](output.txt))

## Summary

The read-only tool `PostgreSQL_execute_select_query` only checks that the query
starts with `SELECT` and then executes it as-is. PostgreSQL functions with side
effects (`pg_read_file`, `lo_export`) can therefore be called through the
"read-only" tool.

## Root cause

`postgres_server.py` rejects queries whose stripped upper-case form does not
start with `SELECT`, then passes the string to asyncpg `conn.fetch()` at
`postgres_server.py:80`.

## Reproduction (PostgreSQL 16)

1. Stage a large object: `SELECT lo_from_bytea(12345, 'PWNED');`
2. Call tool `PostgreSQL_execute_select_query`:

```json
{"query":"SELECT pg_read_file('/etc/passwd') AS passwd, lo_export(12345, '/work/pwned.txt') AS marker"}
```

3. Observe: the result rows contain `/etc/passwd` and `/work/pwned.txt` is
   created on the database host.

**Precondition:** the configured database role must be permitted to call these
functions (superuser, or `pg_read_server_files` / `pg_write_server_files`). With
an ordinary role the file access fails, but the `SELECT`-prefix check is
bypassed either way and any other side-effecting function callable by that role
still runs.

## Impact

File read and file write on the database server through a tool presented as
read-only. The practical impact depends on the privileges of the configured
database role.

## Suggested fix

Run the "read-only" tool with a least-privilege role inside a read-only
transaction, and restrict functions such as `pg_read_file`, `lo_export` and
`COPY`.

