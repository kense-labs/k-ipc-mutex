import std;
import ipc_mutex from "..";

fn main() {
    var m = ipc_mutex::ProcMutex { .. };
    let l1 = ipc_mutex::acquire_lock(m, 100);
    assert(l1.ok && !l1.recovered && m.owner_pid == 100);

    let busy = ipc_mutex::acquire_lock(m, 200);
    assert(!busy.ok && busy.rc == 2);
    assert(ipc_mutex::mutex_diagnostic(busy.rc) == "mutex currently held by live peer process");

    m.owner_dead = true;
    let rec = ipc_mutex::acquire_lock(m, 200);
    assert(rec.ok && rec.recovered && m.owner_pid == 200 && m.recoveries == 1);
    let e1 = ipc_mutex::acquire_lock(m, 0);
    assert(!e1.ok && e1.rc == 1);
    print("E2E OK");
}
