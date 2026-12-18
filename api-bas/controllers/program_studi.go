package controllers

import (
	"database/sql"
	"encoding/json"
	"errors"
	"log"
	"net/http"
	"strings"
	"unicode/utf8"

	"api-bas/models"
	"github.com/go-sql-driver/mysql"
)

const maxRequestBodyBytes = 1 << 20 // 1 MB

func response(w http.ResponseWriter, status int, data interface{}) {
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(status)
	if err := json.NewEncoder(w).Encode(data); err != nil {
		log.Printf("gagal encode response JSON: %v", err)
	}
}

func errorResponse(w http.ResponseWriter, status int, message string) {
	response(w, status, map[string]interface{}{
		"status":  false,
		"message": message,
	})
}

func handleDBError(w http.ResponseWriter, contextLabel string, err error) {
	var mysqlErr *mysql.MySQLError
	if errors.As(err, &mysqlErr) {
		switch mysqlErr.Number {
		case 1062:
			errorResponse(w, http.StatusConflict, "Data program studi sudah terdaftar")
			return
		case 1406:
			errorResponse(w, http.StatusBadRequest, "Panjang data melebihi batas kolom")
			return
		}
	}
	log.Printf("%s: %v", contextLabel, err)
	errorResponse(w, http.StatusInternalServerError, "Terjadi kesalahan pada database")
}

func trimPtr(s *string) *string {
	if s == nil {
		return nil
	}
	v := strings.TrimSpace(*s)
	return &v
}

func checkMaxLen(value *string, max int, field string) string {
	if value != nil && utf8.RuneCountInString(*value) > max {
		return field + " melebihi batas maksimum karakter"
	}
	return ""
}

func normalizeAndValidateProgramStudi(p *models.ProgramStudi, requireCode bool) string {
	p.KdProgstudi = strings.TrimSpace(p.KdProgstudi)
	p.NamaProgstudi = strings.TrimSpace(p.NamaProgstudi)
	p.NameProgstudi = strings.TrimSpace(p.NameProgstudi)
	p.NamaSingkat = trimPtr(p.NamaSingkat)
	p.KdFakultas = trimPtr(p.KdFakultas)
	p.KdProdiNpm = trimPtr(p.KdProdiNpm)
	p.KodeS1 = trimPtr(p.KodeS1)
	p.KodeD3 = trimPtr(p.KodeD3)
	p.IDProdiFeeder = trimPtr(p.IDProdiFeeder)

	if requireCode {
		if p.KdProgstudi == "" || p.NamaProgstudi == "" || p.NameProgstudi == "" {
			return "kd_progstudi, nama_progstudi, dan name_progstudi wajib diisi"
		}
		if utf8.RuneCountInString(p.KdProgstudi) != 1 {
			return "kd_progstudi harus terdiri dari 1 karakter"
		}
	} else {
		if p.NamaProgstudi == "" || p.NameProgstudi == "" {
			return "nama_progstudi dan name_progstudi wajib diisi"
		}
	}

	if utf8.RuneCountInString(p.NamaProgstudi) > 25 {
		return "nama_progstudi maksimal 25 karakter"
	}
	if utf8.RuneCountInString(p.NameProgstudi) > 100 {
		return "name_progstudi maksimal 100 karakter"
	}
	if msg := checkMaxLen(p.NamaSingkat, 2, "nama_singkat"); msg != "" {
		return msg
	}
	if msg := checkMaxLen(p.KdFakultas, 1, "kd_fakultas"); msg != "" {
		return msg
	}
	if msg := checkMaxLen(p.KdProdiNpm, 1, "kd_prodi_npm"); msg != "" {
		return msg
	}
	if msg := checkMaxLen(p.KodeS1, 5, "kode_S1"); msg != "" {
		return msg
	}
	if msg := checkMaxLen(p.KodeD3, 5, "kode_D3"); msg != "" {
		return msg
	}
	if msg := checkMaxLen(p.IDProdiFeeder, 100, "id_prodi_feeder"); msg != "" {
		return msg
	}

	return ""
}

type scanner interface {
	Scan(dest ...interface{}) error
}

func scanProgramStudi(s scanner) (models.ProgramStudi, error) {
	var p models.ProgramStudi

	var namaSingkat, kdFakultas, kdProdiNpm sql.NullString
	var kodeS1, kodeD3, idFeeder sql.NullString

	err := s.Scan(
		&p.KdProgstudi,
		&p.NamaProgstudi,
		&p.NameProgstudi,
		&namaSingkat,
		&kdFakultas,
		&kdProdiNpm,
		&kodeS1,
		&kodeD3,
		&idFeeder,
	)

	if err != nil {
		return p, err
	}

	if namaSingkat.Valid {
		p.NamaSingkat = &namaSingkat.String
	}
	if kdFakultas.Valid {
		p.KdFakultas = &kdFakultas.String
	}
	if kdProdiNpm.Valid {
		p.KdProdiNpm = &kdProdiNpm.String
	}
	if kodeS1.Valid {
		p.KodeS1 = &kodeS1.String
	}
	if kodeD3.Valid {
		p.KodeD3 = &kodeD3.String
	}
	if idFeeder.Valid {
		p.IDProdiFeeder = &idFeeder.String
	}

	return p, nil
}

const selectProgramStudi = `
	SELECT
		kd_progstudi,
		nama_progstudi,
		name_progstudi,
		nama_singkat,
		kd_fakultas,
		kd_prodi_npm,
		kode_S1,
		kode_D3,
		id_prodi_feeder
	FROM program_studi
`

func GetProgramStudi(w http.ResponseWriter, r *http.Request) {
	rows, err := models.DB.QueryContext(
		r.Context(),
		selectProgramStudi+" ORDER BY kd_progstudi",
	)

	if err != nil {
		handleDBError(w, "GetProgramStudi.Query", err)
		return
	}
	defer rows.Close()

	data := []models.ProgramStudi{}

	for rows.Next() {
		p, err := scanProgramStudi(rows)
		if err != nil {
			handleDBError(w, "GetProgramStudi.Scan", err)
			return
		}
		data = append(data, p)
	}

	if err := rows.Err(); err != nil {
		handleDBError(w, "GetProgramStudi.RowsErr", err)
		return
	}

	response(w, http.StatusOK, map[string]interface{}{
		"status":  true,
		"message": "Data program studi berhasil diambil",
		"data":    data,
	})
}

func GetProgramStudiByID(w http.ResponseWriter, r *http.Request) {
	id := strings.TrimSpace(strings.TrimPrefix(r.URL.Path, "/program_studi/"))

	if id == "" || strings.Contains(id, "/") || utf8.RuneCountInString(id) != 1 {
		errorResponse(w, http.StatusBadRequest, "ID tidak valid")
		return
	}

	p, err := scanProgramStudi(
		models.DB.QueryRowContext(
			r.Context(),
			selectProgramStudi+" WHERE kd_progstudi = ?",
			id,
		),
	)

	if errors.Is(err, sql.ErrNoRows) {
		errorResponse(w, http.StatusNotFound, "Program studi tidak ditemukan")
		return
	}

	if err != nil {
		handleDBError(w, "GetProgramStudiByID", err)
		return
	}

	response(w, http.StatusOK, map[string]interface{}{
		"status":  true,
		"message": "Detail program studi berhasil diambil",
		"data":    p,
	})
}

func CreateProgramStudi(w http.ResponseWriter, r *http.Request) {
	r.Body = http.MaxBytesReader(w, r.Body, maxRequestBodyBytes)
	defer r.Body.Close()

	var p models.ProgramStudi
	dec := json.NewDecoder(r.Body)
	dec.DisallowUnknownFields()

	if err := dec.Decode(&p); err != nil {
		errorResponse(w, http.StatusBadRequest, "Format JSON tidak valid")
		return
	}

	if msg := normalizeAndValidateProgramStudi(&p, true); msg != "" {
		errorResponse(w, http.StatusBadRequest, msg)
		return
	}

	_, err := models.DB.ExecContext(r.Context(), `
		INSERT INTO program_studi (
			kd_progstudi,
			nama_progstudi,
			name_progstudi,
			nama_singkat,
			kd_fakultas,
			kd_prodi_npm,
			kode_S1,
			kode_D3,
			id_prodi_feeder
		) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
	`,
		p.KdProgstudi,
		p.NamaProgstudi,
		p.NameProgstudi,
		p.NamaSingkat,
		p.KdFakultas,
		p.KdProdiNpm,
		p.KodeS1,
		p.KodeD3,
		p.IDProdiFeeder,
	)

	if err != nil {
		handleDBError(w, "CreateProgramStudi.Insert", err)
		return
	}

	response(w, http.StatusCreated, map[string]interface{}{
		"status":  true,
		"message": "Program studi berhasil ditambahkan",
		"data":    p,
	})
}

func UpdateProgramStudi(w http.ResponseWriter, r *http.Request) {
	id := strings.TrimSpace(strings.TrimPrefix(r.URL.Path, "/program_studi/"))

	if id == "" || strings.Contains(id, "/") || utf8.RuneCountInString(id) != 1 {
		errorResponse(w, http.StatusBadRequest, "ID tidak valid")
		return
	}

	r.Body = http.MaxBytesReader(w, r.Body, maxRequestBodyBytes)
	defer r.Body.Close()

	var p models.ProgramStudi
	dec := json.NewDecoder(r.Body)
	dec.DisallowUnknownFields()

	if err := dec.Decode(&p); err != nil {
		errorResponse(w, http.StatusBadRequest, "Format JSON tidak valid")
		return
	}

	if msg := normalizeAndValidateProgramStudi(&p, false); msg != "" {
		errorResponse(w, http.StatusBadRequest, msg)
		return
	}

	result, err := models.DB.ExecContext(r.Context(), `
		UPDATE program_studi SET
			nama_progstudi = ?,
			name_progstudi = ?,
			nama_singkat = ?,
			kd_fakultas = ?,
			kd_prodi_npm = ?,
			kode_S1 = ?,
			kode_D3 = ?,
			id_prodi_feeder = ?
		WHERE kd_progstudi = ?
	`,
		p.NamaProgstudi,
		p.NameProgstudi,
		p.NamaSingkat,
		p.KdFakultas,
		p.KdProdiNpm,
		p.KodeS1,
		p.KodeD3,
		p.IDProdiFeeder,
		id,
	)

	if err != nil {
		handleDBError(w, "UpdateProgramStudi.Update", err)
		return
	}

	affected, err := result.RowsAffected()
	if err != nil {
		handleDBError(w, "UpdateProgramStudi.RowsAffected", err)
		return
	}

	if affected == 0 {
		var exists int
		err := models.DB.QueryRowContext(
			r.Context(),
			"SELECT 1 FROM program_studi WHERE kd_progstudi = ?", id,
		).Scan(&exists)

		if errors.Is(err, sql.ErrNoRows) {
			errorResponse(w, http.StatusNotFound, "Program studi tidak ditemukan")
			return
		}
		if err != nil {
			handleDBError(w, "UpdateProgramStudi.Exists", err)
			return
		}
	}

	p.KdProgstudi = id

	response(w, http.StatusOK, map[string]interface{}{
		"status":  true,
		"message": "Program studi berhasil diperbarui",
		"data":    p,
	})
}

func DeleteProgramStudi(w http.ResponseWriter, r *http.Request) {
	id := strings.TrimSpace(strings.TrimPrefix(r.URL.Path, "/program_studi/"))

	if id == "" || strings.Contains(id, "/") || utf8.RuneCountInString(id) != 1 {
		errorResponse(w, http.StatusBadRequest, "ID tidak valid")
		return
	}

	result, err := models.DB.ExecContext(
		r.Context(),
		"DELETE FROM program_studi WHERE kd_progstudi = ?",
		id,
	)

	if err != nil {
		handleDBError(w, "DeleteProgramStudi.Delete", err)
		return
	}

	affected, err := result.RowsAffected()
	if err != nil {
		handleDBError(w, "DeleteProgramStudi.RowsAffected", err)
		return
	}

	if affected == 0 {
		errorResponse(w, http.StatusNotFound, "Program studi tidak ditemukan")
		return
	}

	response(w, http.StatusOK, map[string]interface{}{
		"status":  true,
		"message": "Program studi berhasil dihapus",
	})
}
