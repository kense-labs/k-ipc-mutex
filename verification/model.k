import std;
import ipc_mutex from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let owners = [0, 100];
    let callers = [0, 100, 200];
    for oi in 0..2 {
        for dead in 0..2 {
            for ci in 0..3 {
                let ow = owners[oi];
                let cp = callers[ci];
                var m = ipc_mutex::ProcMutex { owner_pid: ow, owner_dead: dead == 1, recoveries: 0 };
                let exp = cp > 0 && (ow == 0 || dead == 1);
                let want_rec = ow != 0 && dead == 1;
                let r = ipc_mutex::acquire_lock(m, cp);
                let post = if exp {
                    r.rc == 0 && r.recovered == want_rec && m.owner_pid == cp && !m.owner_dead
                } else {
                    r.rc > 0 && m.owner_pid == ow
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
