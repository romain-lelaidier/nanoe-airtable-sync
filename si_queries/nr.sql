with

materiel as (
    select
        nrd.network_id as nr_id,
        nrd.device_count as quantite,
        d.name as article,
        concat(
            replace(replace(replace(d.name, ';', ','), '[', '('), ']', ')'),
            ' [',
            nrd.device_count,
            ']'
        ) as description
    from network_device nrd
    left join device d
        on d.id = nrd.device_id
    where nrd.date_deletion is null
),

materiel_par_nr as (
    select
        m.nr_id as nr_id,
        string_agg(m.description, ' ; ') as materiel
    from materiel m
    group by m.nr_id
)

select
    cast(nr.name as int) as n,
    case
	    when nr.status like '%%network%%' then 'en service'
	    else 'projet'
	end as statut,
    (nr.deleted_at is not null) as supprime,
    nr.deleted_at as date_suppression,
    cast(ne.owner as varchar) as ne,
    z.name as zone,
    a.nom as agence,
    nr.cryptage as cryptage,
    nr.date_start_service as date_mes,
    nr.total_cost as cout_total,
    nr.localization_lat as latitude,
    nr.localization_long as longitude,
    nr.total_power as puissance,
    m.materiel as materiel
from network nr
left join nano_entrepreneur ne 
	on nr.id = ne.network_id
	and ne.end_date is null
left join zone z
	on nr.zone_id = z.id
left join agence a
    on z.agence_id = a.id
left join materiel_par_nr m
    on nr.id = m.nr_id