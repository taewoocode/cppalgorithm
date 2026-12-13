#include <bits/stdc++.h>
using namespace std;

int start;
int endTime;

string solution(string m, vector<string> musicinfos) {
    string answer = "(None)";
    int maxTime = 0;

    for (int i = 0; i < musicinfos.size(); i++) {
        stringstream ss(musicinfos[i]);

        string startStr, endStr, title, score;

        getline(ss, startStr, ',');
        getline(ss, endStr, ',');
        getline(ss, title, ',');
        getline(ss, score, ',');

        start = stoi(startStr.substr(0, 2)) * 60
              + stoi(startStr.substr(3, 2));

        endTime = stoi(endStr.substr(0, 2)) * 60
            + stoi(endStr.substr(3, 2));

        int run_time = endTime - start;

        string makeString = "";

        for (int j = 0; j < run_time; j++) {
            makeString += score[j % score.size()];
        }

        if (makeString.find(m) != string::npos) {
            if (run_time > maxTime) {
                maxTime = run_time;
                answer = title;
            }
        }
    }

    return answer;
}