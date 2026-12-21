namespace ipc_mutex;

import std;
import .internal.ipc_mutex_core;

struct ProcMutex {
    owner_pid:  i64  = 0,
    owner_dead: bool = false,
    recoveries: i64  = 0,
}

struct LockResult {
    ok:        bool = false,
    rc:        i64  = 0,
    recovered: bool = false,
    owner:     i64  = 0,
}

inline fn mutex_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid caller pid"; }
    return "mutex currently held by live peer process";
}

inline fn acquire_lock(m: ProcMutex&, caller_pid: i64) -> LockResult {
    if !ipc_mutex_core::pid_valid(caller_pid) {
        return LockResult { ok: false, rc: 1, owner: m.owner_pid, .. };
    }
    if m.owner_pid != 0 && !m.owner_dead {
        return LockResult { ok: false, rc: 2, owner: m.owner_pid, .. };
    }
    let rec = m.owner_pid != 0 && m.owner_dead;
    if rec { m.recoveries += 1; }
    m.owner_pid = caller_pid;
    m.owner_dead = false;
    return LockResult { ok: true, rc: 0, recovered: rec, owner: caller_pid };
}
