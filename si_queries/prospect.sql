with

regularisations as (
    select
        co.customer_id as customer_id,
        co.date_creation as date,
        co.user_id as agent
    from customer_operations co
    where co.operation_type = 'device regularization'
)

select
    c.id as n,
    c.custom_number as n_client,
    c.status as statut,
    c.firstname as nom,
    trim(lower(c.job)) as metier,
    c.phone_number as telephone,
    z.name as zone,
    c.localization_lat as latitude,
    c.localization_long as longitude,
    nr.name as nr,
    c.date_join_network as date_raccordement,
    o.title as forfait,

    c.date_creation as date_creation,
    c.workflow_state as progres,
    c.total_price_estimation as montant_devis,
    c.balance as balance,

    (r.date is not null) as regularise,
    r.date as date_regularisation,
    cast(r.agent as varchar) as agent_regularisation

from customer c
left join zone z
    on z.id = c.zone
left join network nr
    on nr.id = c.network_id
left join offers o
    on o.id = c.offer
left join regularisations r
	on r.customer_id = c.id