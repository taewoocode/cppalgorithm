/* ============================================================
   COROWN.USERS 인덱스 & 실행계획(Execution Plan) 연습
   접속: corown/corown@//localhost:1521/freepdb1
   ============================================================ */


/* ---------- 1. 샘플데이터 대량 추가 (5 ~ 1004번, 이름 반복 + 희귀값 1건) ---------- */
DELETE FROM USERS WHERE USER_ID >= 5;

BEGIN
  FOR i IN 5..1003 LOOP
    INSERT INTO USERS VALUES (
      i,
      CASE MOD(i,5)
        WHEN 0 THEN '김철수'
        WHEN 1 THEN '이영희'
        WHEN 2 THEN '박민수'
        WHEN 3 THEN '최지훈'
        ELSE '정다은'
      END
    );
  END LOOP;
  INSERT INTO USERS VALUES (1004, '홍길동');   -- 1004건 중 1건뿐인 희귀값
  COMMIT;
END;
/

SELECT USER_NM, COUNT(*) FROM USERS GROUP BY USER_NM ORDER BY 2 DESC;


/* ---------- 2. 인덱스 없는 상태에서 실행계획 확인 ---------- */
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'USERS');

EXPLAIN PLAN FOR
SELECT * FROM USERS WHERE USER_NM = '이영희';   -- 흔한 값 (201/1004, 약 20%)
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL,NULL,'BASIC ROWS COST +PREDICATE'));
-- 예상: TABLE ACCESS FULL (인덱스가 없으니 당연히 전체스캔)

EXPLAIN PLAN FOR
SELECT * FROM USERS WHERE USER_NM = '홍길동';   -- 희귀한 값 (1/1004)
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL,NULL,'BASIC ROWS COST +PREDICATE'));
-- 예상: 역시 TABLE ACCESS FULL


/* ---------- 3. 단일 컬럼 인덱스 생성 후 비교 ---------- */
-- 아래 CREATE INDEX를 직접 실행해서 인덱스를 만들어보세요.
CREATE INDEX IDX_USERS_NM ON USERS(USER_NM);
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'USERS');

EXPLAIN PLAN FOR
SELECT * FROM USERS WHERE USER_NM = '홍길동';   -- 선택도 높음(0.1%)
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL,NULL,'BASIC ROWS COST +PREDICATE'));
-- 예상: INDEX RANGE SCAN(IDX_USERS_NM) -> TABLE ACCESS BY INDEX ROWID BATCHED
--       Cost 3 -> 2 로 감소. access("USER_NM"='홍길동') 로 predicate 표시될 것.

EXPLAIN PLAN FOR
SELECT * FROM USERS WHERE USER_NM = '이영희';   -- 선택도 낮음(20%)
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL,NULL,'BASIC ROWS COST +PREDICATE'));
-- 예상: 인덱스를 만들어도 여전히 TABLE ACCESS FULL이 선택될 것 (Cost 3)
--       => 조건에 걸리는 비율이 높으면(대략 5~15% 초과) 옵티마이저가 인덱스를 안 씀


/* ---------- 4. 복합 인덱스(커버링 인덱스) ---------- */
-- 아래 CREATE INDEX를 직접 실행해서 복합 인덱스를 만들어보세요.
CREATE INDEX IDX_USERS_NM_ID ON USERS(USER_NM, USER_ID);
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER, 'USERS');

EXPLAIN PLAN FOR
SELECT USER_ID FROM USERS WHERE USER_NM = '이영희';   -- SELECT 절도 인덱스 컬럼만 사용
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY(NULL,NULL,'BASIC ROWS COST +PREDICATE'));
-- 예상: INDEX RANGE SCAN 한 줄로 끝날 것 (TABLE ACCESS 단계 자체가 사라짐)
--       조회할 컬럼이 전부 인덱스 안에 있어서 테이블을 아예 안 읽음 = 커버링 인덱스
--       Cost 2 로 더 감소


/* ============================================================
   실행계획 읽는 법 요약
   ============================================================

   1) 읽는 순서
      들여쓰기가 깊은(안쪽) 단계, Id 번호가 큰 단계부터 먼저 실행되고
      그 결과를 바깥쪽(Id가 작은) 단계가 받아서 처리한다.
      예) Id 1 (INDEX RANGE SCAN) 이 먼저 실행 -> Id 0 (SELECT STATEMENT) 이 최종 결과.

   2) 자주 보는 Operation
      - TABLE ACCESS FULL              : 테이블 전체를 처음부터 끝까지 읽음.
                                          조건에 걸리는 비율이 높을 때 오히려 더 빠름.
      - INDEX RANGE SCAN               : 인덱스에서 조건에 맞는 구간만 스캔.
                                          선택도(걸리는 행 비율)가 낮을 때 유리.
      - INDEX UNIQUE SCAN              : PK/UNIQUE 인덱스로 정확히 1건 탐색.
      - TABLE ACCESS BY INDEX ROWID
        (BATCHED)                      : 인덱스로 찾은 ROWID로 실제 테이블 행을 가져옴.
                                          이 단계가 없으면 인덱스만으로 끝난 것(커버링 인덱스).

   3) Rows / Cost 컬럼
      - Rows : 옵티마이저가 통계 기반으로 추정한 결과 건수 (실제 값 아님).
      - Cost : 절대적인 시간(초) 단위가 아니라, 여러 실행계획 후보 중
               상대적으로 비교하기 위한 지표. 옵티마이저는 Cost가 가장 낮은
               계획을 선택한다.

   4) Predicate Information: access vs filter
      - access(...) : 인덱스/테이블에 "찾아 들어가는" 조건. 효율적
                       (인덱스라면 해당 구간만 스캔).
      - filter(...) : 일단 읽어온 데이터 중에서 "걸러내는" 조건.
                       TABLE ACCESS FULL 뒤에 주로 나오며 상대적으로 비효율적.

   5) 결론
      인덱스가 있다고 무조건 쓰이는 게 아니라, 조건에 걸리는 데이터 비율이
      낮을 때(대략 테이블의 5~15% 미만)만 옵티마이저가 인덱스를 선택한다.
      위 실습에서 '이영희'(20%)는 인덱스가 있어도 FULL SCAN,
      '홍길동'(0.1%)은 INDEX RANGE SCAN을 선택한 것이 그 예시.
   ============================================================ */
