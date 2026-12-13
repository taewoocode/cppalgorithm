#include<bits/stdc++.h>
using namespace std;
int main(){
    int c;
    cin >> c;
    while(c--){
        int n;
        cin >> n;
        list<int> v;
        for(int i = 0; i < n; i++){
            v.push_back(i);
        }
        list<int>::iterator it = v.begin();
        if(it == v.end()) v.begin();


    }

    return 0;
}