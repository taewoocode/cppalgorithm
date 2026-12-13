#include<bits/stdc++.h>
using namespace std;
typedef long long ll;

int solution(vector<vector<int>> signals) {
    int answer = -1;
    int n = signals.size();
    
    //12 % 5 -> 2
    ll limit = 1;
    for(int i = 0; i < n; i++){
        int G = signals[i][0];
        int Y = signals[i][1];
        int R = signals[i][2];
        limit *= (G + Y + R);
    }

    for(int t = 1; t <= limit; t++){
        bool yellow = true;

        for(int i = 0; i < n; i++){
            int G = signals[i][0];
            int Y = signals[i][1];
            int R = signals[i][2];
            int cycle = G + Y + R;
            
            int phase = (t - 1) % cycle;
            if(!(phase >= G && phase < G + Y)) {
                yellow = false;
                break;
            }
        }

        if(yellow) {
            answer = t;
            break;
        }
    }
    return answer;
}
