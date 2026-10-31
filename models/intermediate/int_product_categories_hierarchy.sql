with recursive category_tree as (
    select
        category_id,
        category_name,
        parent_category_id,
        category_id as ancestor_id,
        category_name as ancestor_name,
        parent_category_id as ancestor_parent_id,
        0 as depth
    from {{ ref('stg_shop__product_categories') }}

    union all

    select
        ct.category_id,
        ct.category_name,
        ct.parent_category_id,
        p.category_id as ancestor_id,
        p.category_name as ancestor_name,
        p.parent_category_id as ancestor_parent_id,
        ct.depth + 1 as depth
    from category_tree as ct
    join {{ ref('stg_shop__product_categories') }} as p
        on ct.ancestor_parent_id = p.category_id
),

category_roots as (
    select
        category_id,
        max(ancestor_name) filter (
            where depth = 1
        ) as parent_category_name,
        max(ancestor_name) filter (
            where ancestor_parent_id is null
        ) as root_category_name
    from category_tree
    group by category_id
)

select
    c.category_id,
    c.category_name,
    r.parent_category_name,
    r.root_category_name
from {{ ref('stg_shop__product_categories') }} as c
left join category_roots as r
    on c.category_id = r.category_id