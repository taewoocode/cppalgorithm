#include<bits/stdc++.h>
using namespace std;
const int INF = 1e6;
int n,cnt;
int main(){
    int n;
    cin >> n;
    for(int i = 2400; i < INF; i++){
        string ret = to_string(i);
        if(ret.find("2400") != string::npos){
            cnt++;
            if(n == cnt) {
                cout << cnt << " : " << ret << '\n';
            }
        }
    }

    return 0;

}