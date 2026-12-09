with

frais_installation_payes as (
    select
        bool_and(dc.paid) as frais_installation_payes,
        min(dc.customer_id) as customer_id
    from device_customer as dc
    left join device as d on dc.device_id = d.id
    where d.name not like '%%Remise%%'
    group by customer_id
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
    fip.frais_installation_payes AS frais_installation_payes
from customer c
left join zone z
    on z.id = c.zone
left join network nr
    on nr.id = c.network_id
left join offers o
    on o.id = c.offer
left join frais_installation_payes as fip
    on c.id = fip.customer_id