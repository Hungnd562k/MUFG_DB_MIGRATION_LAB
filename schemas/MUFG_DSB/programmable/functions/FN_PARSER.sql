CREATE OR REPLACE FUNCTION               fn_parser (toParse IN VARCHAR, delim IN VARCHAR)
  RETURN delimted_list
AS  
   l_delimted_list  delimted_list := delimted_list();
BEGIN
  SELECT REGEXP_SUBSTR (toParse,'[^'||delim||']+',1,LEVEL) 
  BULK COLLECT INTO l_delimted_list
  FROM DUAL 
    CONNECT BY REGEXP_SUBSTR (toParse,'[^'||delim||']+',1,LEVEL) IS NOT NULL;
  RETURN l_delimted_list;
END FN_PARSER;
/
