#include <algorithm>
#include <iostream>
#include <vector>

using namespace std;

/*
 * FORMAT:
 *
 * ITER
 *
 * TIME
 * ELAPSED
 * INCOMING
 *
 * BEFORE
 * LEAKED
 * AFTER
 *
 * FINAL
 * STATUS
 */

int main() {
    int bucket_capacity = 10;
    int leak_rate = 2;
    int current_capacity = 0;
    int time = 0;

    vector<int> packets = {6, 5, 4, 3, 8};

    for (int i = 0; i < packets.size(); i++) {
        cout << "\n\n============== ";
        cout << "Iter: " << i + 1 << " ==============\n";
        cout << "Time: " << time << '\n';

        int old_time = time;
        int current_time = time + 1;
        time++;

        cout << "Elapsed: " << current_time - old_time << '\n';

        int incoming = packets[i];
        cout << "Incoming: " << incoming << '\n';
        cout << "Before: " << current_capacity << '\n';

        int leaked = min(current_capacity, leak_rate);
        current_capacity -= leaked;

        cout << "Leaked: " << leaked << '\n';
        cout << "After: " << current_capacity << '\n';

        if (current_capacity + incoming > bucket_capacity) {
            cout << "Final: " << current_capacity << '\n';
            cout << "Status: REJECTED\n";
        } else {
            current_capacity += incoming;
            cout << "Final: " << current_capacity << '\n';
            cout << "Status: ACCEPTED\n";
        }
    }
}
