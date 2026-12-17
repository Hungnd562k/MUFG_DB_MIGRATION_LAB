CREATE OR REPLACE FUNCTION                   get_balance_type (
    p_tltxcd    VARCHAR2,
    p_txtype    VARCHAR2,
    p_incr_or_decr VARCHAR2,
    p_quantity  NUMBER,
    p_restrictedqtty    NUMBER
)
RETURN VARCHAR2
IS
    -- Author: Hungnd
    -- Purpose: trả ra loại chứng khoán tăng giảm liên quan tới từng loại giao dịch
    -- Ver: 04.20250917.01
    tradeqtty VARCHAR2(50) DEFAULT 'TDCN';
    restrictedqtty VARCHAR2(50) DEFAULT 'HCCN';
    listingqtty VARCHAR2(50) DEFAULT 'Chờ GD TDCN';
    relistingqtty VARCHAR2(50) DEFAULT 'Chờ  GD HCCN';
    blockedqtty VARCHAR2(50) DEFAULT 'Phong toả';
    depositedqtty VARCHAR2(50) DEFAULT 'Lưu ký';
    pendingCancelBalance VARCHAR2(50) DEFAULT 'Chờ huỷ';
    odblockqtty VARCHAR2(50) DEFAULT 'Phong toả';
    mor_re_wait_pend VARCHAR2(50) DEFAULT 'Chờ giải toả';
    mortage VARCHAR2(50) DEFAULT 'CK cầm cố';
    morqttypend VARCHAR2(50) DEFAULT 'CK cầm cố chờ GD';
    otherqtty VARCHAR2(50) DEFAULT 'Số dư LK tại TC khác';
    chothanhtoan VARCHAR2(50) DEFAULT 'Chờ thanh toán';
    re_block_waiting_qtty VARCHAR2(50) DEFAULT 'Chờ giải toả';
    nettingqtty VARCHAR2(50) DEFAULT 'Chờ thanh toán';
    unknown VARCHAR2(50) DEFAULT 'unknown';
BEGIN
    IF p_tltxcd IN ('2223','2226','2227','2226','2228','2266','2267','2224') THEN
        IF p_txtype LIKE '%13' AND (p_quantity - p_restrictedqtty) > 0 THEN
            RETURN tradeqtty;
        ELSIF p_txtype LIKE '%13' AND (p_quantity - p_restrictedqtty) < 0 THEN
            RETURN restrictedqtty;
        ELSIF p_txtype LIKE '%12' AND (p_quantity - p_restrictedqtty) > 0 THEN
            RETURN listingqtty;
        ELSIF p_txtype LIKE '%12' AND (p_quantity - p_restrictedqtty) < 0 THEN
            RETURN relistingqtty;
        END IF;
    ELSIF p_tltxcd IN ('2241') THEN
        IF p_incr_or_decr = 'INCR' THEN
            RETURN blockedqtty;
        ELSE
            RETURN tradeqtty;
        END IF;
    ELSIF p_tltxcd IN ('2242') THEN
        IF p_incr_or_decr = 'INCR' THEN
            RETURN tradeqtty;
        ELSE
            RETURN blockedqtty;
        END IF;
    ELSIF p_tltxcd IN ('2253') THEN
        IF p_incr_or_decr = 'INCR' THEN
            RETURN 'unknown';
        ELSE
            RETURN tradeqtty;
        END IF;
    ELSIF p_tltxcd IN ('2262') THEN
        IF p_incr_or_decr = 'INCR' THEN
            RETURN pendingCancelBalance;
        ELSE
            RETURN tradeqtty;
        END IF;
    ELSIF p_tltxcd IN ('2248') THEN
        IF p_incr_or_decr = 'INCR' THEN
            RETURN listingqtty;
        ELSE
            RETURN unknown;
        END IF;
    ELSIF p_tltxcd IN ('2288','2289') THEN
        RETURN tradeqtty;
    ELSIF p_tltxcd IN ('2268') THEN
        IF p_incr_or_decr = 'INCR' THEN
            RETURN tradeqtty;
        ELSE
            RETURN listingqtty;
        END IF;
    ELSIF p_tltxcd IN ('2299') THEN
        RETURN tradeqtty;
    ELSIF p_tltxcd IN ('2205') THEN
        IF p_incr_or_decr = 'DECR' THEN
            RETURN depositedqtty;
        ELSE
            IF p_txtype LIKE '%13' THEN
                RETURN tradeqtty;
            ELSIF p_txtype LIKE '%12' THEN
                RETURN restrictedqtty;
            ELSE
                RETURN unknown;
            END IF;
        END IF;
    ELSIF p_tltxcd IN ('2213') THEN
        RETURN tradeqtty;
    ELSIF p_tltxcd IN ('2269') THEN
        IF p_incr_or_decr = 'INCR' THEN
            RETURN restrictedqtty;
        ELSIF p_incr_or_decr = 'DECR' THEN
            RETURN tradeqtty;
        END IF;
    ELSIF p_tltxcd IN ('2206') THEN
        IF p_incr_or_decr = 'INCR' THEN
            RETURN tradeqtty;
        ELSIF p_incr_or_decr = 'DECR' THEN
            RETURN restrictedqtty;
        END IF;
    ELSIF p_tltxcd IN ('2207') THEN
        IF p_incr_or_decr = 'INCR' THEN
            RETURN tradeqtty;
        ELSIF p_incr_or_decr = 'DECR' THEN
            RETURN odblockqtty;
        END IF;
    ELSIF p_tltxcd = '2208' THEN
        RETURN unknown;
    ELSIF p_tltxcd = '2249' THEN
        RETURN tradeqtty;
    ELSIF  p_tltxcd = '2245' THEN
        IF p_incr_or_decr = 'INCR' THEN
            IF p_txtype LIKE '%13' THEN
                RETURN tradeqtty;
            ELSIF p_txtype LIKE '%12' THEN
                RETURN listingqtty;
            END IF;
        ELSE
            RETURN mor_re_wait_pend;
        END IF;
    ELSIF p_tltxcd = '2230' THEN
        IF p_txtype LIKE '%13' AND p_incr_or_decr = 'INCR' THEN
            RETURN mortage;
        ELSIF p_txtype LIKE '%13' AND p_incr_or_decr = 'DECR' THEN
            RETURN tradeqtty;
        ELSIF p_txtype LIKE '%12' AND p_incr_or_decr = 'INCR' THEN
            RETURN morqttypend;
        ELSIF p_txtype LIKE '%12' AND p_incr_or_decr = 'DECR' THEN
            RETURN listingqtty;
        END IF;
    ELSIF p_tltxcd = '3304' THEN
        RETURN otherqtty;
    ELSIF p_tltxcd = '3306' THEN
        RETURN tradeqtty;
    ELSIF p_tltxcd = '2301' THEN
        IF p_incr_or_decr = 'INCR' THEN
            RETURN listingqtty;
        ELSIF p_incr_or_decr = 'DECR' THEN
            RETURN relistingqtty;
        END IF;
    ELSIF p_tltxcd = '2294' THEN
        IF p_txtype IN ('10','12','13','14','15','17') THEN
            RETURN tradeqtty;
        ELSIF p_txtype IN ('16','18','19') THEN
            RETURN chothanhtoan;
        ELSIF p_txtype IN ('11') THEN
            RETURN listingqtty;
        END IF;
    ELSIF p_tltxcd IN ('4511','2302') THEN
        IF p_incr_or_decr = 'INCR' THEN
            RETURN listingqtty;
        ELSIF p_incr_or_decr = 'DECR' THEN
            RETURN relistingqtty;
        END IF;
    ELSIF p_tltxcd = '2330' THEN
        IF p_incr_or_decr = 'INCR' THEN
            RETURN mortage;
        ELSE
            RETURN tradeqtty;
        END IF;
    ELSIF p_tltxcd IN ('2353','2355') THEN
        IF p_incr_or_decr = 'INCR' THEN
            RETURN tradeqtty;
        ELSIF p_incr_or_decr = 'DECR' THEN
            RETURN re_block_waiting_qtty;
        END IF;
    ELSIF p_tltxcd = '3890' THEN
        RETURN tradeqtty;
    ELSIF p_tltxcd = '2298' THEN
        RETURN nettingqtty;
    END IF;

    /*IF p_tltxcd = '2205' THEN
        pkg_log.logmsg('@@@ DEBUG p_tltxcd: ' || p_tltxcd || ', p_txtype: '
            || p_txtype || ', p_incr_or_decr: '
            || p_incr_or_decr || ', p_quantity: '
            || p_quantity || ', p_restrictedqtty: '
            || p_restrictedqtty);
    END IF;*/

    -- Nếu không match bất kỳ điều kiện nào
    RETURN unknown;
END;
/
