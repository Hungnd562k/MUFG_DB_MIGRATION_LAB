CREATE OR REPLACE PACKAGE                             string_fnc
  IS

TYPE t_array IS TABLE OF VARCHAR2(100)
   INDEX BY BINARY_INTEGER;

FUNCTION NVS_SPLIT(p_in_string VARCHAR2, p_delim VARCHAR2) RETURN t_array;

END;
/

CREATE OR REPLACE PACKAGE BODY                             string_fnc
IS

FUNCTION NVS_SPLIT
(
    p_in_string VARCHAR2,
    p_delim VARCHAR2
) RETURN t_array
IS
    i       NUMBER :=0;
    pos     NUMBER :=0;
    lv_str  VARCHAR2(4000) := p_in_string;
    strings t_array;
BEGIN
      -- determine first chuck of string
      pos := instr(lv_str,p_delim,1,1);
      --dbms_output.put_line(p_in_string);
      -- while there are chunks left, loop
    WHILE ( pos != 0) LOOP

          -- increment counter
          i := i + 1;

          -- create array element for chuck of string
          --dbms_output.put_line(substr(lv_str,1,pos-1));

          strings(i) := substr(lv_str,1,pos-1);

          -- remove chunk from string
          lv_str := substr(lv_str,pos+1,length(lv_str));

          -- determine next chunk
          pos := instr(lv_str,p_delim,1,1);

          --dbms_output.put_line(strings(i));

          -- no last chunk, add to array
          IF pos = 0 THEN
             strings(i+1) := lv_str;
             --dbms_output.put_line('last' || strings(i+1));
          END IF;
    END LOOP;

      -- return ARRAY
    dbms_output.put_line(strings.COUNT);
    RETURN strings;

EXCEPTION
WHEN OTHERS THEN
    dbms_output.put_line('loi roi');
END NVS_SPLIT;


END;
/
