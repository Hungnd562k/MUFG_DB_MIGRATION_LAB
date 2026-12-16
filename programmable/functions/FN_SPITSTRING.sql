CREATE OR REPLACE FUNCTION               fn_spitstring (toParse IN VARCHAR, delim IN VARCHAR)
  RETURN delimted_list
AS
   l_delimted_list  delimted_list := delimted_list();
BEGIN

    WITH DATA AS (
        SELECT toParse AS str FROM dual
    )
    SELECT trim(regexp_substr(replace(str, delim, ' '||delim), '[^'||delim||']+', 1, LEVEL)) AS str
    BULK COLLECT INTO l_delimted_list
    FROM DATA
    CONNECT BY instr(str, delim, 1, LEVEL - 1) > 0;

    RETURN l_delimted_list;

END fn_SpitString;
/
