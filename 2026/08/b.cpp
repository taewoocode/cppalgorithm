#include<bits/stdc++.h>
using namespace std;
int visited[100000];

string solution(string X, string Y) {
    string answer = "";

    for(int i = 0; i < X.size(); i++){
        for(int j = 0; j < Y.size(); j++){
            if(visited[j] == 0 && X[i] == Y[j]){
                answer += X[i];
                visited[j] = 1;
                break;
            }
        }
    }

    if(answer.empty()){
        return "-1";
    }

    sort(answer.begin(), answer.end(), greater<char>());

    if(answer[0] == '0') return "0";

    return answer;
}