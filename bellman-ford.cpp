#include <iostream>
#include <vector>
using namespace std;

vector<int> bellmanford(int V, vector<vector<int>>& edges, int src) {
    const int INF = 1e8;
    vector<int> dist(V, INF);
    dist[src] = 0;

    for (int i = 0; i < V; i++) {
        for (auto& e : edges) {
            if (dist[e[0]] != INF && dist[e[0]] + e[2] < dist[e[1]]) {
                if (i == V - 1) {
                    return {-1};
                }
                dist[e[1]] = dist[e[0]] + e[2];
            }
        }
    }

    return dist;
}

int main() {
    int V = 5, src = 0;
    vector<vector<int>> edges = {{0, 1, 6}, {0, 2, 6}, {1, 3, -1}, {2, 1, -2},
                                 {2, 3, 4}, {2, 4, 3}, {3, 4, 3}};

    auto answer = bellmanford(V, edges, src);

    cout << "Shortest distances from source\n";

    if (answer == vector<int>{-1}) {
        cout << "Negative-weight cycle detected\n";
        return 0;
    }

    for (int v = 0; v < V; v++) {
        cout << src << " -> " << v << " : " << (answer[v] == 1e8 ? "INF" : to_string(answer[v]))
             << '\n';
    }
}
