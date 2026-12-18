-- Boash Academic System (BAS) — MySQL 8.4 Init Schema
-- Derived from database/raw/db_bas.sql (17 tables) with MySQL 8.4 compatibility fixes:
--   * Target database changed from `master` to `bas`
--   * All tables standardized to InnoDB + utf8mb4_0900_ai_ci
--   * Zero-date defaults ('0000-00-00') replaced for MySQL 8.4 strict mode
--   * Added PRIMARY KEY + AUTO_INCREMENT on tbl_kehadiran
--   * Removed redundant indexes on mahasiswa and kehadiran

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

CREATE DATABASE IF NOT EXISTS `bas`
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE `bas`;

DROP TABLE IF EXISTS `bimbingan_data`;
CREATE TABLE `bimbingan_data` (
  `kd_bimbingan` int NOT NULL AUTO_INCREMENT,
  `thn_akademik` varchar(9) NOT NULL,
  `npm` varchar(12) NOT NULL,
  `tgl_mulai` date NOT NULL,
  `tgl_selesai` date DEFAULT NULL,
  `judul` text NOT NULL,
  `topik` varchar(255) NOT NULL,
  `permasalahan` text NOT NULL,
  `nip` varchar(12) NOT NULL,
  `proposal` int NOT NULL DEFAULT '0',
  `sk_proposal` varchar(100) NOT NULL DEFAULT '',
  `status_proposal` int NOT NULL DEFAULT '0',
  `tugas_akhir` int NOT NULL DEFAULT '0',
  `sk_tugas_akhir` varchar(100) NOT NULL DEFAULT '',
  `status_tugas_akhir` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`kd_bimbingan`),
  KEY `idx_bimbingan_thn_akademik` (`thn_akademik`),
  KEY `idx_bimbingan_npm` (`npm`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

DROP TABLE IF EXISTS `dosen`;
CREATE TABLE `dosen` (
  `nip` varchar(12) NOT NULL DEFAULT '',
  `nid` varchar(12) NOT NULL COMMENT 'NID Dosen',
  `nidn` varchar(12) NOT NULL COMMENT 'NIDN Dosen',
  `nama` varchar(50) NOT NULL DEFAULT '',
  `tempat_lahir` varchar(30) DEFAULT NULL,
  `tgl_lahir` date DEFAULT NULL,
  `agama` varchar(15) DEFAULT NULL,
  `kelamin` char(1) DEFAULT NULL,
  `perkawinan` char(1) DEFAULT NULL,
  `warga_negara` varchar(30) DEFAULT NULL,
  `alamat` varchar(50) DEFAULT NULL,
  `kodepos` varchar(8) DEFAULT NULL,
  `tlp_rumah` varchar(15) DEFAULT NULL,
  `handphone` varchar(15) DEFAULT NULL,
  `email` varchar(50) DEFAULT NULL,
  `nm_istri_suami` varchar(50) DEFAULT NULL,
  `tgl_lahir_istri_suami` date DEFAULT NULL,
  `pekerjaan_istri_suami` varchar(30) DEFAULT NULL,
  `jumlah_anak` tinyint DEFAULT NULL,
  `nama_perusahaan` varchar(30) DEFAULT NULL,
  `almt_perusahaan` varchar(50) DEFAULT NULL,
  `jabatan_perusahaan` varchar(30) DEFAULT NULL,
  `telp_perusahaan` varchar(15) DEFAULT NULL,
  `jabatan_fungsional` varchar(50) DEFAULT NULL,
  `sk_fungsional` varchar(50) DEFAULT NULL,
  `foto` varchar(100) DEFAULT NULL,
  `status` char(1) DEFAULT NULL COMMENT '1=Tetap; 2=Tidak Tetap',
  `fungsi` char(1) NOT NULL DEFAULT '1' COMMENT '1=Edukatif; 2=Non Edukatif',
  `tahun_masuk` varchar(4) DEFAULT NULL,
  `bWebShow` char(1) NOT NULL DEFAULT '0',
  `cuser_entry` varchar(12) DEFAULT NULL,
  `dentry` datetime DEFAULT NULL,
  `cuser_update` varchar(12) DEFAULT NULL,
  `dupdate` datetime DEFAULT NULL,
  PRIMARY KEY (`nip`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

DROP TABLE IF EXISTS `fakultas`;
CREATE TABLE `fakultas` (
  `kd_fakultas` char(1) NOT NULL,
  `nama_fakultas` varchar(50) NOT NULL,
  `name_fakultas` varchar(50) NOT NULL,
  `nama_singkat` varchar(10) NOT NULL,
  PRIMARY KEY (`kd_fakultas`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

DROP TABLE IF EXISTS `fin_mhs_payment`;
CREATE TABLE `fin_mhs_payment` (
  `nid` int NOT NULL AUTO_INCREMENT,
  `npm` varchar(11) DEFAULT NULL,
  `thn_akademik` varchar(9) DEFAULT NULL,
  `semester` varchar(6) DEFAULT NULL,
  `dpayment` date DEFAULT NULL,
  `npayment` double DEFAULT NULL,
  `cketerangan` varchar(100) DEFAULT NULL,
  `cuser_entry` varchar(12) DEFAULT NULL,
  `dentry` datetime DEFAULT NULL,
  `cuser_update` varchar(12) DEFAULT NULL,
  `dupdate` datetime DEFAULT NULL,
  `bdeleted` char(1) DEFAULT '0' COMMENT '1=Deleted',
  `cuser_delete` varchar(12) DEFAULT NULL,
  `ddelete` datetime DEFAULT NULL,
  `reg_id` varchar(10) DEFAULT NULL,
  `ntype` tinyint NOT NULL DEFAULT '0' COMMENT '1=Pendaftaran; 2=DPPS',
  PRIMARY KEY (`nid`),
  KEY `idx_fin_payment_npm` (`npm`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

DROP TABLE IF EXISTS `jadwal_mk`;
CREATE TABLE `jadwal_mk` (
  `id` int NOT NULL AUTO_INCREMENT,
  `kd_progstudi` char(1) NOT NULL DEFAULT '',
  `kd_jenjang` char(1) NOT NULL DEFAULT '',
  `kd_kelas` char(1) NOT NULL DEFAULT '',
  `kd_ruang` varchar(4) NOT NULL DEFAULT '',
  `kd_matkul` varchar(10) NOT NULL DEFAULT '',
  `nip` varchar(12) DEFAULT NULL,
  `nip_pengampu` varchar(12) DEFAULT NULL,
  `hari` varchar(6) NOT NULL DEFAULT '',
  `jam_mulai` varchar(8) DEFAULT '00:00:00',
  `jam_selesai` varchar(8) DEFAULT '00:00:00',
  `tahun` char(1) DEFAULT NULL,
  `tri_semester` char(1) NOT NULL DEFAULT '',
  `thn_akademik` varchar(9) NOT NULL DEFAULT '',
  `semester` char(1) NOT NULL,
  `tanggal` date DEFAULT NULL,
  `group_id_nonreg` int DEFAULT NULL,
  `session` int NOT NULL,
  `nsession` char(1) NOT NULL DEFAULT '1',
  `ctype` char(1) NOT NULL DEFAULT '1' COMMENT '1=Pertemuan;2=Quis;3=UTS;4=UAS',
  `cuser_entry` varchar(12) DEFAULT NULL,
  `dentry` datetime DEFAULT NULL,
  `cuser_update` varchar(12) DEFAULT NULL,
  `dupdate` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `kd_progstudi` (`kd_progstudi`),
  KEY `kd_jenjang` (`kd_jenjang`),
  KEY `kd_kelas` (`kd_kelas`),
  KEY `kd_matkul` (`kd_matkul`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

DROP TABLE IF EXISTS `kehadiran`;
CREATE TABLE `kehadiran` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `userid` varchar(12) DEFAULT NULL,
  `jam_login` varchar(8) DEFAULT '00:00:00',
  `kd_matkul` varchar(10) NOT NULL DEFAULT '',
  `kd_kelas` char(1) DEFAULT NULL,
  `tanggal` date NOT NULL,
  `keterangan` char(1) NOT NULL DEFAULT '',
  `session` char(2) NOT NULL DEFAULT '',
  `tahun` char(1) NOT NULL DEFAULT '',
  `tri_semester` char(1) NOT NULL DEFAULT '',
  `thn_akademik` varchar(9) NOT NULL DEFAULT '',
  `semester` char(1) NOT NULL,
  `group_id_nonreg` int DEFAULT NULL,
  `cuser_update` varchar(12) DEFAULT NULL,
  `dupdate` datetime DEFAULT NULL,
  `bhadir_check` char(1) NOT NULL DEFAULT '0',
  `bganti_check` char(1) NOT NULL DEFAULT '0',
  `cuser_pic` varchar(12) DEFAULT NULL,
  `dpic_check` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx` (`kd_matkul`, `kd_kelas`, `tanggal`),
  KEY `userid` (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

DROP TABLE IF EXISTS `kelas`;
CREATE TABLE `kelas` (
  `kd_kelas` char(1) NOT NULL DEFAULT '',
  `nama_kelas` varchar(15) DEFAULT NULL,
  `balumni` char(1) NOT NULL DEFAULT '0' COMMENT 'Menentukan apakah kelas menerima alumni',
  PRIMARY KEY (`kd_kelas`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

DROP TABLE IF EXISTS `kontrak_mk`;
CREATE TABLE `kontrak_mk` (
  `id` int NOT NULL AUTO_INCREMENT,
  `npm` varchar(11) DEFAULT NULL,
  `kd_matkul` varchar(10) NOT NULL DEFAULT '',
  `kd_kelas` char(1) NOT NULL DEFAULT '',
  `tahun` char(1) DEFAULT NULL,
  `tri_semester` char(1) NOT NULL DEFAULT '',
  `thn_akademik` varchar(9) NOT NULL DEFAULT '',
  `semester` char(1) NOT NULL,
  `thn_akademik_now` varchar(9) NOT NULL,
  `semester_now` varchar(6) NOT NULL,
  `group_id_nonreg` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `npm` (`npm`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

DROP TABLE IF EXISTS `mahasiswa`;
CREATE TABLE `mahasiswa` (
  `npm` varchar(11) NOT NULL DEFAULT '',
  `npm_lama` varchar(20) DEFAULT NULL,
  `nama` varchar(50) NOT NULL DEFAULT '',
  `tempat_lahir` varchar(30) DEFAULT NULL,
  `tgl_lahir` varchar(10) DEFAULT NULL,
  `agama` varchar(20) DEFAULT NULL,
  `kelamin` char(1) DEFAULT NULL,
  `perkawinan` char(1) DEFAULT NULL,
  `warga_negara` varchar(15) DEFAULT NULL,
  `alamat` text,
  `cprovinsi` varchar(100) NOT NULL DEFAULT '',
  `kodepos` varchar(8) DEFAULT NULL,
  `tlp_rumah` varchar(15) DEFAULT NULL,
  `handphone` varchar(15) DEFAULT NULL,
  `email` varchar(50) DEFAULT NULL,
  `asal_sekolah` varchar(75) DEFAULT NULL,
  `almt_sekolah` text,
  `jurusan_sekolah` varchar(50) DEFAULT NULL,
  `tahun_lulus` varchar(4) DEFAULT NULL,
  `nama_perusahaan` varchar(75) DEFAULT NULL,
  `almt_perusahaan` text,
  `bagian_perusahaan` varchar(50) DEFAULT NULL,
  `jabatan_perusahaan` varchar(50) DEFAULT NULL,
  `telp_perusahaan` varchar(15) DEFAULT NULL,
  `nama_ortu` varchar(50) NOT NULL DEFAULT '',
  `almt_ortu` text,
  `telp_ortu` varchar(15) DEFAULT NULL,
  `pekerjaan_ortu` varchar(50) DEFAULT NULL,
  `biaya_kuliah` varchar(25) DEFAULT NULL,
  `penghasilan` varchar(15) DEFAULT NULL,
  `kd_progstudi` char(1) NOT NULL DEFAULT '',
  `kd_jenjang` char(1) NOT NULL DEFAULT '',
  `minat` varchar(40) DEFAULT NULL,
  `kd_kelas` char(1) NOT NULL DEFAULT '',
  `tahun_masuk` varchar(9) NOT NULL DEFAULT '',
  `info_daftar` varchar(25) DEFAULT NULL,
  `foto` varchar(30) DEFAULT NULL,
  `status` char(1) DEFAULT NULL COMMENT '0=Tidak Aktif;1=Aktif;2=Cuti;3=Drop Out;4=Lulus',
  `pt_asal` varchar(30) DEFAULT NULL,
  `pt_fakultas` varchar(30) DEFAULT NULL,
  `pt_jenjang` varchar(15) DEFAULT NULL,
  `pt_sks` char(3) DEFAULT '0',
  `pt_ipk` varchar(5) DEFAULT NULL,
  `masuk_smt` char(2) NOT NULL DEFAULT '',
  `group_id_nonreg` tinyint DEFAULT NULL,
  `balumni` char(1) DEFAULT NULL,
  `bshift` char(1) NOT NULL DEFAULT '0',
  `nik` varchar(30) DEFAULT NULL,
  `cuser_entry` varchar(12) DEFAULT NULL,
  `dentry` datetime DEFAULT NULL,
  `cuser_update` varchar(12) DEFAULT NULL,
  `dupdate` datetime DEFAULT NULL,
  `id_mahasiswa_feeder` varchar(60) DEFAULT NULL,
  `id_registrasi_mahasiswa_feeder` varchar(70) DEFAULT NULL,
  `google_id` varbinary(200) DEFAULT NULL,
  PRIMARY KEY (`npm`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

DROP TABLE IF EXISTS `matkul`;
CREATE TABLE `matkul` (
  `kd_matkul` varchar(10) NOT NULL DEFAULT '',
  `nm_matkul` varchar(100) DEFAULT NULL,
  `nm_matkul_ina` varchar(100) DEFAULT NULL,
  `nm_matkul_short` varchar(50) DEFAULT NULL,
  `sks` tinyint DEFAULT NULL,
  `deskripsi` text,
  `kd_kategori_mk` char(1) DEFAULT NULL,
  `ctujuan` text,
  `cuser_entry` varchar(12) DEFAULT NULL,
  `dentry` datetime DEFAULT NULL,
  `cuser_update` varchar(12) DEFAULT NULL,
  `dupdate` datetime DEFAULT NULL,
  `id_matkul_feeder` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`kd_matkul`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

DROP TABLE IF EXISTS `matkul_paket`;
CREATE TABLE `matkul_paket` (
  `id` int NOT NULL AUTO_INCREMENT,
  `kd_progstudi` char(1) NOT NULL DEFAULT '',
  `kd_jenjang` char(1) NOT NULL DEFAULT '',
  `kd_kelas` char(1) NOT NULL DEFAULT '',
  `kd_matkul` varchar(10) NOT NULL DEFAULT '',
  `tahun` char(1) DEFAULT NULL,
  `tri_semester` char(1) DEFAULT NULL,
  `thn_akademik` varchar(9) DEFAULT NULL,
  `semester` char(1) NOT NULL,
  `group_id_nonreg` tinyint DEFAULT NULL,
  `cuser_entry` varchar(12) DEFAULT NULL,
  `dentry` datetime DEFAULT NULL,
  `cuser_update` varchar(12) DEFAULT NULL,
  `dupdate` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

DROP TABLE IF EXISTS `nilai`;
CREATE TABLE `nilai` (
  `id` int NOT NULL AUTO_INCREMENT,
  `kd_matkul` varchar(10) NOT NULL DEFAULT '',
  `npm` varchar(11) DEFAULT NULL,
  `uas` double NOT NULL DEFAULT '0',
  `uts` double NOT NULL DEFAULT '0',
  `quis` double NOT NULL DEFAULT '0',
  `tugas` double NOT NULL DEFAULT '0',
  `hadir` double NOT NULL DEFAULT '0',
  `seminar` double NOT NULL DEFAULT '0',
  `bimbingan` double NOT NULL DEFAULT '0',
  `makalah` double NOT NULL DEFAULT '0',
  `lisan` double NOT NULL DEFAULT '0',
  `na_uas` double NOT NULL DEFAULT '0',
  `na_uts` double NOT NULL DEFAULT '0',
  `na_quis` double NOT NULL DEFAULT '0',
  `na_tugas` double NOT NULL DEFAULT '0',
  `na_hadir` double NOT NULL DEFAULT '0',
  `na_seminar` double NOT NULL DEFAULT '0',
  `na_makalah` double NOT NULL DEFAULT '0',
  `na_bimbingan` double NOT NULL DEFAULT '0',
  `na_lisan` double NOT NULL DEFAULT '0',
  `hm` varchar(2) DEFAULT NULL,
  `na` double DEFAULT NULL,
  `am` double NOT NULL DEFAULT '0',
  `mutu` double NOT NULL DEFAULT '0',
  `nip` varchar(12) NOT NULL DEFAULT '',
  `thn_akademik` varchar(9) NOT NULL DEFAULT '',
  `semester` char(1) NOT NULL,
  `tahun` char(1) NOT NULL DEFAULT '',
  `tri_semester` char(1) NOT NULL DEFAULT '',
  `bmanual` tinyint DEFAULT NULL,
  `cuserid` varchar(12) NOT NULL DEFAULT '' COMMENT 'User Yang Entry',
  `dentry` datetime DEFAULT NULL COMMENT 'Waktu Entry',
  PRIMARY KEY (`id`),
  KEY `npm` (`npm`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

DROP TABLE IF EXISTS `program_studi`;
CREATE TABLE `program_studi` (
  `kd_progstudi` char(1) NOT NULL DEFAULT '',
  `nama_progstudi` varchar(25) NOT NULL DEFAULT '',
  `name_progstudi` varchar(100) NOT NULL,
  `nama_singkat` varchar(2) DEFAULT NULL,
  `kd_fakultas` char(1) DEFAULT NULL,
  `kd_prodi_npm` char(1) DEFAULT NULL COMMENT 'Kode awalan npm',
  `kode_S1` varchar(5) DEFAULT NULL COMMENT 'Kode di ijazah',
  `kode_D3` varchar(5) DEFAULT NULL,
  `id_prodi_feeder` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`kd_progstudi`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

DROP TABLE IF EXISTS `setting`;
CREATE TABLE `setting` (
  `id` int NOT NULL AUTO_INCREMENT,
  `sebelum_mk` tinyint DEFAULT NULL,
  `setelah_mk` tinyint DEFAULT NULL,
  `akhir_absen` tinyint DEFAULT NULL,
  `waktu_sks` tinyint DEFAULT NULL,
  `tri_semester` char(1) DEFAULT NULL,
  `status` char(1) DEFAULT NULL,
  `thn_akademik` char(9) DEFAULT NULL,
  `semester` varchar(6) NOT NULL,
  `dprint` date DEFAULT NULL,
  `pmb_thn_akademik` char(9) NOT NULL DEFAULT '',
  `thn_akademik_nilai_baru` varchar(255) DEFAULT NULL,
  `semester_nilai_baru` varchar(20) DEFAULT NULL,
  `tanggal_mulai_efektif` date DEFAULT NULL,
  `tanggal_akhir_efektif` date DEFAULT NULL,
  `tanggal_tutup_daftar` date DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

DROP TABLE IF EXISTS `staff`;
CREATE TABLE `staff` (
  `nip` varchar(12) NOT NULL DEFAULT '',
  `nama` varchar(50) NOT NULL DEFAULT '',
  `tempat_lahir` varchar(30) DEFAULT NULL,
  `tgl_lahir` date DEFAULT NULL,
  `agama` varchar(15) DEFAULT NULL,
  `kelamin` char(1) DEFAULT NULL,
  `perkawinan` char(1) DEFAULT NULL,
  `warga_negara` varchar(30) DEFAULT NULL,
  `alamat` varchar(50) DEFAULT NULL,
  `kodepos` varchar(8) DEFAULT NULL,
  `tlp_rumah` varchar(15) DEFAULT NULL,
  `handphone` varchar(15) DEFAULT NULL,
  `email` varchar(50) DEFAULT NULL,
  `nm_istri_suami` varchar(50) DEFAULT NULL,
  `tgl_lahir_istri_suami` date DEFAULT NULL,
  `pekerjaan_istri_suami` varchar(30) DEFAULT NULL,
  `jumlah_anak` tinyint DEFAULT NULL,
  `foto` varchar(20) DEFAULT NULL,
  `status` char(1) DEFAULT NULL,
  `fungsi_jabatan` char(1) DEFAULT NULL,
  `tahun_masuk` varchar(4) DEFAULT NULL,
  `kode_jabatan` int NOT NULL DEFAULT '0',
  `cuser_entry` varchar(12) DEFAULT NULL,
  `dentry` datetime DEFAULT NULL,
  `cuser_update` varchar(12) DEFAULT NULL,
  `dupdate` datetime DEFAULT NULL,
  PRIMARY KEY (`nip`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

DROP TABLE IF EXISTS `tbl_kehadiran`;
CREATE TABLE `tbl_kehadiran` (
  `kd_kehadiran` int NOT NULL AUTO_INCREMENT,
  `npm` varchar(15) NOT NULL,
  `waktu` datetime NOT NULL,
  `jenis` varchar(10) NOT NULL,
  PRIMARY KEY (`kd_kehadiran`),
  KEY `idx_tbl_kehadiran_npm` (`npm`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

DROP TABLE IF EXISTS `user`;
CREATE TABLE `user` (
  `userid` varchar(12) NOT NULL DEFAULT '',
  `nama` varchar(75) DEFAULT NULL,
  `pass` varchar(50) DEFAULT NULL,
  `roleid` tinyint DEFAULT NULL,
  `status` char(1) NOT NULL DEFAULT '',
  `aktif` char(1) NOT NULL DEFAULT '',
  `login_name` varchar(50) DEFAULT NULL,
  `babsen` tinyint DEFAULT NULL,
  `bperwalian` tinyint DEFAULT NULL,
  `bujian` tinyint NOT NULL DEFAULT '0',
  `pass_sha1` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`userid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

SET FOREIGN_KEY_CHECKS = 1;
