CREATE OR REPLACE FUNCTION split_string
  ( p_string IN VARCHAR2,
    p_delimiter IN VARCHAR2
) RETURN sys.odcivarchar2list AS
    l_string VARCHAR2(32767) := p_string;
    l_list   sys.odcivarchar2list := sys.odcivarchar2list();
    l_pos    PLS_INTEGER;
BEGIN
    LOOP
        l_pos := INSTR(l_string, p_delimiter);
        EXIT WHEN l_pos = 0;
        l_list.EXTEND;
        l_list(l_list.COUNT) := SUBSTR(l_string, 1, l_pos - 1);
        l_string := SUBSTR(l_string, l_pos + LENGTH(p_delimiter));
    END LOOP;
    IF l_string IS NOT NULL THEN
        l_list.EXTEND;
        l_list(l_list.COUNT) := l_string;
    END IF;
    RETURN l_list;
END;
/
