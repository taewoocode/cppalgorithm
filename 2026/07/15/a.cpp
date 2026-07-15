#include<bits/stdc++.h>
using namespace std;
int n, m, mx;
const int max_n = 1004;
int visited[max_n][max_n];
int a[max_n][max_n];
const int dy[] = {-1,0,1,0};
const int dx[] = {0,1,0,-1};

void go(int y, int x){
    memset(visited, 0, sizeof(visited));
    visited[y][x] = 1;
    queue<pair<int,int>> pq;
    pq.push({y,x});

    while(pq.size()){
        tie(y,x) = pq.front(), pq.pop();

        for(int i = 0; i < 4; i++){
            int ny = y + dy[i];
            int nx = x + dx[i];
            if(ny < 0 || nx < 0 || ny >= n || nx >= m ) continue;
            if(visited[ny][nx]) continue;
            if(a[ny][nx] == 'W') continue;
            visited[ny][nx] = visited[y][x] + 1;
            pq.push({ny,nx});
            mx = max(mx, visited[ny][nx]);
        }
    }
    return;
}

int main(){
    ios_base::sync_with_stdio(false), cin.tie(NULL), cout.tie(NULL);
    cin >> n;
    
    for(int i = 0; i < n; i++){
        for(int j = 0; j < m; j++){
            cin >> a[i][j];
        }
    }

    for(int i = 0; i < n; i++){
        for(int j = 0; j < m; j++){
            if(a[i][j] == 'L') {
                go(i,j);
            }
        }
    }

    cout << mx - 1 << '\n';

    return 0;
    
}