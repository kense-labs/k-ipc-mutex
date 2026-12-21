namespace ipc_mutex_core;

import std;

inline fn pid_valid(pid: i64) -> bool {
    return pid > 0;
}
