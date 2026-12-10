with

last_tension as (
    select distinct on (data_record_id)     -- Une seule ligne par RS
        data_record_id,
        min,    -- Tension minimale
        max,    -- Tension maximale
        day     -- Date de la mesure
    from f_tension_record_agg_network       -- Table des relevés de tension par RS
    order by data_record_id, day desc       -- Tri pour obtenir la mesure la plus récente pour les valeurs de tension qui sont multiples dans la table PgAdmin
)

select
    d.id as "id",
    nr.name as "nr",
    d.owner_id as "agent",
    cast(rc.customer_id as varchar) as "prospect",
    d.record_date::date as "date",
    d.previous_date as "date_releve_precedente",
    d.rs_ok as "rs_ok",
    d.rtc_ok as "rtc_ok",
    d.heure_ok as "heure_ok",
    d.time_delay as "difference_heure",
    d.sd_ok as "sd_ok",
    d.nb_unusual_start as "nb_demarrages_anormaux",
    t.min as "t_min",
    t.max as "t_max",
    rc.energy_percentage as "pourcentage_energie",
    rc.credit as "credit",
    rc.suspend_p as "suspend_p",
    rc.suspend_e as "suspend_e",
    rc.suspend_s as "suspend_s"
from data_record d
inner join network nr on d.network_id = nr.id
left join last_tension t on t.data_record_id = d.id
left join rs_customer rc on rc.datarecord_id = d.id
where d.synthetical_record = true and d.record_date::date >= '2026-07-01'