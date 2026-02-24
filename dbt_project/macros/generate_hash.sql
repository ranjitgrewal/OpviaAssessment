{% macro generate_hash(columns) %}
    HASH(
        {% for col in columns %}
            LOWER(TRIM({{ col }})){% if not loop.last %}, {% endif %}
        {% endfor %}
    )
{% endmacro %}
