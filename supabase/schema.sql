-- Table
-- table Kampus
create table kampus (
    id int primary key,
    nama text not null
);
-- table Dosen
create table dosen (
    id serial primary key, 
    nidn text unique,
    nama text not null, 
    jurusan text,
    email text
);
-- table Mahasiswa
create mahasiswa (
    id serial primary key,
    nim text unique, 
    nama text not null,
    jurusan text, 
    semester int, 
    kampus_id int references kampus
);
-- table Mata Kuliah
create table matakuliah (
    id serial primary key, 
    kode text unique, 
    nama text not null,
    sks int not null,
    semester int
);
-- table Ruangan
create table ruangan (
    id serial primary key,
    nama text not null,
    kampus_id int not null references kampus
);
-- table User
create table users (
    id uuid primary key references auth.user on delete cascade,
    nama text,
    role text not null default 'mahasiswa' check(role in('admin', 'dosen', 'mahasiswa')),
    mahasiswa_id int references mahasiswa
);
-- table Jadwal
create table jadwal (
    id serial primary key,
    matakuliah_id int not null references matakuliah,
    dosen_id int not null references dosen,
    ruangan_id int references ruangan, 
    kampus_id int references kampus,
    hari int not null check(hari between 1 and 7), 
    jam_mulai time not null,
    jam_selesai time not null check(jam_selesai>jam_mulai)
);
-- table Kelas Pengganti
create table kelas_pengganti (
    id serial primary key,
    jadwal_id int not null references jadwal on delete cascade,
    tanggal_asal date,
    tanggal_pengganti date not null,
    alasan text,
    status text not null default 'menunggu' check(status in('menunggu', 'disetujui', 'ditolak'))
);
-- table Kalender Akademik
create table kalender_akademik (
    id serial primary key,
    judul text not null,
    jenis text not null check(jenis in('perkuliahan', 'libur', 'ujian')),
    mulai date not null,
    selesai date not null
);
-- table Pengumuman
create table pengumuman (
    id serial primary key,
    judul text not null,
    tanggal date default current_date
);
-- table Remider
create table remider (
    id serial primary key,
    user_id uuid not null default auth.id() references users on delete cascade,
    judul text not null,
    tanggal date not null
);
-- Menghitung IPK
-- table Nilai
create table nilai (
    mahasiswa_id int references mahasiswa,
    matakuliah_id int references matakuliah,
    bobot numeric not null check(bobot between 0 and 4),
    primary key(mahasiswa_id, matakuliah_id)
);

-- function 
-- ngecek yang login siapa
create function id_admin() 
    returns 
        boolean Language sql security definer 
    set search_path=public as $$select 
    exists(
        select 1 from users where id=auth.uid() and role='admin'
    )$$;

-- RLS (aturan keamanan) & mengaktifkan real-time
-- perulangan untuk dijalankan setiap table
do $$declare t text; begin
    foreach t in array
        array[
            'kampus',
            'dosen',
            'mahasiswa',
            'matakuliah',
            'ruangan',
            'users',
            'jadwal',
            'kelas_pengganti',
            'kalender_akademik',
            'pengumuman',
            'remider',
            'nilai'
        ]
    loop
        -- mengunci table tanpa aturan yang mengizinkan
        execute format(
            'alter table %I enable row level seecurity',
            t
        );
        -- admin boleh CRUD
        execute format(
            'create policy admin on %I for all to authenticated using(is_admin()) with check(is_admin())',
            t
        );
        -- perubahan data dikirim langsung ke aplikasi
        execute format(
            'alter publication supabase_realtime add table %I',
            t
        );
        -- semua user yang login boleh membaca
        if t not in ('user', 'remider', 'nilai')
            then execute format(
                'create policy baca on %I for select to authenticated using(true)',
                t
            );
        end if;
    end loop;
end $$;
-- user hanya bisa melihat barisnya sendiri, tidak bisa merubah peran
create policy sendiri
    on users
    for select to authenticated
    using(id=auth.uid());
-- User bisa CRUD remider miliknya
create policy sendiri
    on remider
    for all to authenticated
    using(user_id=auth.uid())
    with check(user_id=auth.uid());
-- mahasiswa hanya bisa melihat nilai sendiri
create policy sendiri
    on nilai
    for select to authenticated
    using(mahasiswa_id=(
        select mahasiswa_id from users where id=auth.uid()
    ));

-- value (isi table)
-- table kampus
insert into kampus
values
(1, 'Purwakarta'),
(2, 'Karawang');
-- table dosen
insert into dosen (nidn, nama)
values
('001', 'Dosen Contoh');
-- table matakuliah
insert into matakuliah (kode, nama, sks)
values
('PW', 'Pemrograman Web', 3),
('MP', 'Mobile Programming', 3);
-- table ruangan
insert into ruangan(nama, kampus_id)
values
('Lab 1', 1),
('R. 201', 2);
-- table jadwal
insert into jadwal (matakuliah_id, dosen_id, ruangan_id, kampus_id, hari, jam_mulai, jam_selesai)
values
(1, 1, 1, 1, 1, '13:00', '15:30'),
(2, 1, 2, 2, 3, '08:00', '10:30'),
(2, 1, 1, 1, 3, '08:00', '10:30');
-- table kalender akademik
insert into kalender_akademik(judul, jenis, mulai, selesai)
values
('Perkuliahan', 'peruliahan', '2026-09-01', '2027-01-31'),
('Tahun Baru', 'libur', '2027-01-01', '2027-01-01');