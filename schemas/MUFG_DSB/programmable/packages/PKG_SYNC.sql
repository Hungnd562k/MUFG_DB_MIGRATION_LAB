CREATE OR REPLACE PACKAGE                             pkg_sync AS 

  -- Author  : HUNGNX2
  -- Created : 11/15/2016 8:44:31 AM
  -- Purpose : SYNC DDDHIST from CSDLDC
  PROCEDURE sync_DDDHIST;
  
  -- Author  : HUNGNX2
  -- Created : 11/15/2016 8:44:31 AM
  -- Purpose : SYNC TMTRAN from CSDLDC
  PROCEDURE sync_TMTRAN;
  
  -- Author  : HUNGNX2
  -- Created : 11/15/2016 8:44:31 AM
  -- Purpose : SYNC TMTRAN EC from CSDLDC
  --PROCEDURE sync_TMTRAN_EC;
  
  -- Author  : HUNGNX2
  -- Created : 11/15/2016 8:44:31 AM
  -- Purpose : SYNC DDTRN2 from CSDLDC
  PROCEDURE sync_DDTRN2;
  
  -- Author  : HUNGNX2
  -- Created : 11/15/2016 8:44:31 AM
  -- Purpose : SYNC ODTIER from CSDLDC
  PROCEDURE sync_ODTIER;
  
  -- Author  : HUNGNX2
  -- Created : 11/15/2016 8:44:31 AM
  -- Purpose : Xu ly du lieu dau ngay
  PROCEDURE sync_BOD;

END PKG_SYNC;
/
