#include<bits/stdc++.h>
using namespace std;
int n,m;
vector<int> selected;


void combi(int start, int depth){
    if(depth == m){
        for(int x : selected){
            cout << x << " ";
        }
        cout << '\n';
        return;
    }

    for(int i = start; i <= n; i++){
        selected.push_back(i);
        combi(i + 1, depth + 1);
        selected.pop_back();
    }

    return;

}
int main(){
    cin >> n >> m;
    combi(1,0);
    return 0;


    return 0;
}