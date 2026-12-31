-- hak akses tamabahan untuk dosen
-- cek user dengan role dosen
create function is_dosen()
    returns boolean Language sql security definer
    set search_path=public as $$select
    exists(
        select 1 from users where id=auth.uid() and role='dosen'
    )$$;
-- dosen boleh CRUD jadwal
create policy dosen
    on jadwal 
    for all to authenticated
    using(id_dosen())
    with check(id_dosen());
-- dosen boleh mengajukan kelas pengganti dengan status 'menunggu'
create policy dosen_ajukan
    on kelas_pengganti 
    for insert to authenticated
    with check(is_dosen() and status='menunggu');