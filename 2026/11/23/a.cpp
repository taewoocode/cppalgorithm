#include<bits/stdc++.h>
using namespace std;

void fn_1(vector<int> v){
    for(int i = 0; i < v.size(); i++){
        auto it = min_element(v.begin() + i, v.end());
        swap(v[i], *it);
    }

    cout << "fn_1" << '\n';
    for(int i = 0; i < v.size(); i++) cout << v[i] << ' ';
    return;
}

int main(){
    // 선택정렬
    vector<int> v{7,4,9,2,5};
    fn_1(v);
    cout << '\n';
    for(int i = 0; i < v.size(); i++){
        int minIdx = i;
        for(int j = i + 1; j < v.size(); j++){
            if(v[minIdx] > v[j]){
                minIdx = j;
            }
        }
        swap(v[i], v[minIdx]);
    }
    for(int i = 0; i < v.size(); i++) cout << v[i] << ' ';
    return 0;
}


