#include <bits/stdc++.h>
using namespace std;

int main() {
    vector<int> v = {5, 2, 8, 1, 3};

    sort(v.begin(), v.end());

    for(size_t i = 0; i < v.size(); i++) {
        cout << v[i] << " ";
    }

    cout << '\n';

    //내림차순
    sort(v.begin(), v.end(), greater<int>());
    for(int i = 0; i < v.size(); i++) cout << v[i] << ' ';
    return 0;
}