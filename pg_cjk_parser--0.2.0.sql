--
--
\echo Use "CREATE EXTENSION pg_cjk_parser" to load this file. \quit

CREATE FUNCTION public.prsd2_cjk_start(IN internal, IN integer)
    RETURNS internal
    LANGUAGE 'c' STRICT
    
AS 'MODULE_PATHNAME', 'prsd2_start'
;


CREATE FUNCTION public.prsd2_cjk_nexttoken(IN internal, IN internal, IN internal)
    RETURNS internal
    LANGUAGE 'c' STRICT
    
AS 'MODULE_PATHNAME', 'prsd2_nexttoken'
;

	
CREATE FUNCTION public.prsd2_cjk_end(IN internal)
    RETURNS void
    LANGUAGE 'c' STRICT
    
AS 'MODULE_PATHNAME', 'prsd2_end'
;

CREATE FUNCTION public.prsd2_cjk_lextype(IN internal)
    RETURNS internal
    LANGUAGE 'c' STRICT
    
AS 'MODULE_PATHNAME', 'prsd2_lextype'
;

CREATE FUNCTION public.prsd2_cjk_headline(IN internal, IN internal, IN tsquery)
    RETURNS internal
    LANGUAGE 'c' STRICT
    
AS 'MODULE_PATHNAME', 'prsd2_headline'
;

CREATE FUNCTION public.cjk_zht2zhs(IN text)
    RETURNS text
    LANGUAGE 'c' STRICT
    
AS 'MODULE_PATHNAME', 'prsd2_zht2zhs'
;
-- An installation made before the parser was part of this script may already
-- hold a hand-made pg_cjk_parser parser. Adopt it instead of creating a twin.
DO $$
DECLARE
    parser_schema oid;
BEGIN
    parser_schema := (SELECT extnamespace FROM pg_extension WHERE extname = 'pg_cjk_parser');

    IF EXISTS (
        SELECT 1 FROM pg_ts_parser p
        WHERE p.prsname = 'pg_cjk_parser' AND p.prsnamespace = parser_schema
    ) THEN
        ALTER EXTENSION pg_cjk_parser ADD TEXT SEARCH PARSER public.pg_cjk_parser;
    ELSE
        CREATE TEXT SEARCH PARSER public.pg_cjk_parser (
            START = public.prsd2_cjk_start,
            GETTOKEN = public.prsd2_cjk_nexttoken,
            END = public.prsd2_cjk_end,
            LEXTYPES = public.prsd2_cjk_lextype,
            HEADLINE = public.prsd2_cjk_headline
        );
    END IF;
END
$$;