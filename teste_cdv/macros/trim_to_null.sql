{% macro trim_to_null(expression) -%}
    NULLIF(TRIM(CAST({{ expression }} AS VARCHAR)), '')
{%- endmacro %}
