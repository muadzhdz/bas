package controllers

import (
	"crypto/sha1"
	"database/sql"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"math"
	"net/http"
	"strconv"
	"strings"
	"time"
	"unicode/utf8"

	"api-bas/models"
)

type ColType string

const (
	ColString   ColType = "string"
	ColInt      ColType = "integer"
	ColFloat    ColType = "number"
	ColDate     ColType = "date"
	ColDateTime ColType = "datetime"
)

type ColumnSpec struct {
	Name      string
	Type      ColType
	MaxLen    int
	Required  bool
	Nullable  bool
	WriteOnly bool
	Example   interface{}
}

type TableSpec struct {
	Name          string
	DisplayName   string
	Tag           string
	PK            string
	AutoIncrement bool
	Columns       []ColumnSpec
}

func (t *TableSpec) columnMap() map[string]ColumnSpec {
	m := make(map[string]ColumnSpec, len(t.Columns))
	for _, c := range t.Columns {
		m[c.Name] = c
	}
	return m
}

func (t *TableSpec) readableColumns() []ColumnSpec {
	out := make([]ColumnSpec, 0, len(t.Columns))
	for _, c := range t.Columns {
		if !c.WriteOnly {
			out = append(out, c)
		}
	}
	return out
}

func (t *TableSpec) pkSpec() ColumnSpec {
	for _, c := range t.Columns {
		if c.Name == t.PK {
			return c
		}
	}
	return ColumnSpec{Name: t.PK, Type: ColString}
}

func validatePKValue(spec ColumnSpec, raw string) (interface{}, string) {
	id := strings.TrimSpace(raw)
	if id == "" || strings.Contains(id, "/") {
		return nil, "ID tidak valid"
	}
	if spec.Type == ColInt {
		v, err := strconv.ParseInt(id, 10, 64)
		if err != nil || v <= 0 {
			return nil, "ID harus berupa angka bulat positif"
		}
		return v, ""
	}
	if spec.MaxLen > 0 && utf8.RuneCountInString(id) > spec.MaxLen {
		return nil, fmt.Sprintf("%s maksimal %d karakter", spec.Name, spec.MaxLen)
	}
	return id, ""
}

func coerceValue(c ColumnSpec, raw interface{}) (interface{}, string) {
	if raw == nil {
		if c.Nullable {
			return nil, ""
		}
		return nil, fmt.Sprintf("%s tidak boleh null", c.Name)
	}

	switch c.Type {
	case ColInt:
		switch v := raw.(type) {
		case float64:
			if math.Trunc(v) != v {
				return nil, fmt.Sprintf("%s harus berupa bilangan bulat", c.Name)
			}
			return int64(v), ""
		case string:
			parsed, err := strconv.ParseInt(strings.TrimSpace(v), 10, 64)
			if err != nil {
				return nil, fmt.Sprintf("%s harus berupa bilangan bulat", c.Name)
			}
			return parsed, ""
		default:
			return nil, fmt.Sprintf("%s harus berupa bilangan bulat", c.Name)
		}

	case ColFloat:
		switch v := raw.(type) {
		case float64:
			return v, ""
		case string:
			parsed, err := strconv.ParseFloat(strings.TrimSpace(v), 64)
			if err != nil {
				return nil, fmt.Sprintf("%s harus berupa angka", c.Name)
			}
			return parsed, ""
		default:
			return nil, fmt.Sprintf("%s harus berupa angka", c.Name)
		}

	case ColDate:
		s, ok := raw.(string)
		if !ok {
			return nil, fmt.Sprintf("%s harus berupa string tanggal (YYYY-MM-DD)", c.Name)
		}
		s = strings.TrimSpace(s)
		if s == "" {
			if c.Nullable {
				return nil, ""
			}
			return nil, fmt.Sprintf("%s wajib diisi (YYYY-MM-DD)", c.Name)
		}
		if _, err := time.Parse("2006-01-02", s); err != nil {
			return nil, fmt.Sprintf("%s harus berformat YYYY-MM-DD", c.Name)
		}
		return s, ""

	case ColDateTime:
		s, ok := raw.(string)
		if !ok {
			return nil, fmt.Sprintf("%s harus berupa string datetime (YYYY-MM-DD HH:MM:SS)", c.Name)
		}
		s = strings.TrimSpace(s)
		if s == "" {
			if c.Nullable {
				return nil, ""
			}
			return nil, fmt.Sprintf("%s wajib diisi (YYYY-MM-DD HH:MM:SS)", c.Name)
		}
		if _, err := time.Parse("2006-01-02 15:04:05", s); err != nil {
			if t, err2 := time.Parse(time.RFC3339, s); err2 == nil {
				return t.Format("2006-01-02 15:04:05"), ""
			}
			return nil, fmt.Sprintf("%s harus berformat YYYY-MM-DD HH:MM:SS", c.Name)
		}
		return s, ""

	default:
		s, ok := raw.(string)
		if !ok {
			return nil, fmt.Sprintf("%s harus berupa string", c.Name)
		}
		s = strings.TrimSpace(s)
		if c.MaxLen > 0 && utf8.RuneCountInString(s) > c.MaxLen {
			return nil, fmt.Sprintf("%s maksimal %d karakter", c.Name, c.MaxLen)
		}
		return s, ""
	}
}

func scanRowMap(cols []ColumnSpec, s scanner) (map[string]interface{}, error) {
	rawVals := make([]interface{}, len(cols))
	ptrs := make([]interface{}, len(cols))
	for i := range cols {
		ptrs[i] = &rawVals[i]
	}

	if err := s.Scan(ptrs...); err != nil {
		return nil, err
	}

	out := make(map[string]interface{}, len(cols))
	for i, c := range cols {
		v := rawVals[i]
		if v == nil {
			out[c.Name] = nil
			continue
		}
		switch val := v.(type) {
		case []byte:
			str := string(val)
			switch c.Type {
			case ColInt:
				if n, err := strconv.ParseInt(str, 10, 64); err == nil {
					out[c.Name] = n
				} else {
					out[c.Name] = str
				}
			case ColFloat:
				if f, err := strconv.ParseFloat(str, 64); err == nil {
					out[c.Name] = f
				} else {
					out[c.Name] = str
				}
			default:
				out[c.Name] = str
			}
		case time.Time:
			if c.Type == ColDate {
				out[c.Name] = val.Format("2006-01-02")
			} else {
				out[c.Name] = val.Format("2006-01-02 15:04:05")
			}
		default:
			out[c.Name] = val
		}
	}
	return out, nil
}

func decodeJSONMap(w http.ResponseWriter, r *http.Request) (map[string]interface{}, bool) {
	r.Body = http.MaxBytesReader(w, r.Body, maxRequestBodyBytes)
	defer r.Body.Close()

	var payload map[string]interface{}
	dec := json.NewDecoder(r.Body)
	if err := dec.Decode(&payload); err != nil || payload == nil {
		errorResponse(w, http.StatusBadRequest, "Format JSON tidak valid")
		return nil, false
	}
	return payload, true
}

func validatePayload(spec *TableSpec, payload map[string]interface{}, isCreate bool) ([]string, []interface{}, string) {
	colMap := spec.columnMap()

	for k := range payload {
		if _, ok := colMap[k]; !ok {
			return nil, nil, fmt.Sprintf("Field tidak dikenal: %s", k)
		}
	}

	cols := make([]string, 0, len(payload))
	vals := make([]interface{}, 0, len(payload))

	for _, c := range spec.Columns {
		if !isCreate && c.Name == spec.PK {
			continue
		}
		if isCreate && spec.AutoIncrement && c.Name == spec.PK {
			if _, provided := payload[c.Name]; !provided {
				continue
			}
		}

		raw, provided := payload[c.Name]
		if !provided {
			if isCreate && c.Required {
				return nil, nil, fmt.Sprintf("%s wajib diisi", c.Name)
			}
			continue
		}

		coerced, errMsg := coerceValue(c, raw)
		if errMsg != "" {
			return nil, nil, errMsg
		}
		if isCreate && c.Required {
			if s, ok := coerced.(string); ok && s == "" {
				return nil, nil, fmt.Sprintf("%s wajib diisi", c.Name)
			}
		}

		cols = append(cols, c.Name)
		vals = append(vals, coerced)
	}

	if len(cols) == 0 {
		return nil, nil, "Tidak ada field yang dikirim untuk diproses"
	}

	return cols, vals, ""
}

func (t *TableSpec) HandleList(w http.ResponseWriter, r *http.Request) {
	readCols := t.readableColumns()
	colNames := make([]string, len(readCols))
	for i, c := range readCols {
		colNames[i] = "`" + c.Name + "`"
	}

	colMap := t.columnMap()
	whereParts := []string{}
	args := []interface{}{}
	for key, values := range r.URL.Query() {
		if key == "limit" || len(values) == 0 {
			continue
		}
		if c, ok := colMap[key]; ok && !c.WriteOnly {
			whereParts = append(whereParts, fmt.Sprintf("`%s` = ?", c.Name))
			args = append(args, strings.TrimSpace(values[0]))
		}
	}

	limit := 100
	if rawLimit := strings.TrimSpace(r.URL.Query().Get("limit")); rawLimit != "" {
		if n, err := strconv.Atoi(rawLimit); err == nil && n > 0 {
			if n > 500 {
				n = 500
			}
			limit = n
		}
	}

	query := fmt.Sprintf("SELECT %s FROM `%s`", strings.Join(colNames, ", "), t.Name)
	if len(whereParts) > 0 {
		query += " WHERE " + strings.Join(whereParts, " AND ")
	}
	query += fmt.Sprintf(" ORDER BY `%s` LIMIT ?", t.PK)
	args = append(args, limit)

	rows, err := models.DB.QueryContext(r.Context(), query, args...)
	if err != nil {
		handleDBError(w, "List."+t.Name, err)
		return
	}
	defer rows.Close()

	data := make([]map[string]interface{}, 0)
	for rows.Next() {
		row, err := scanRowMap(readCols, rows)
		if err != nil {
			handleDBError(w, "ListScan."+t.Name, err)
			return
		}
		data = append(data, row)
	}
	if err := rows.Err(); err != nil {
		handleDBError(w, "ListRowsErr."+t.Name, err)
		return
	}

	response(w, http.StatusOK, map[string]interface{}{
		"status":  true,
		"message": fmt.Sprintf("Data %s berhasil diambil", t.DisplayName),
		"data":    data,
	})
}

func (t *TableSpec) HandleGetByID(w http.ResponseWriter, r *http.Request) {
	rawID := strings.TrimPrefix(r.URL.Path, "/"+t.Name+"/")
	pkVal, errMsg := validatePKValue(t.pkSpec(), rawID)
	if errMsg != "" {
		errorResponse(w, http.StatusBadRequest, errMsg)
		return
	}

	readCols := t.readableColumns()
	colNames := make([]string, len(readCols))
	for i, c := range readCols {
		colNames[i] = "`" + c.Name + "`"
	}

	query := fmt.Sprintf("SELECT %s FROM `%s` WHERE `%s` = ?", strings.Join(colNames, ", "), t.Name, t.PK)
	row, err := scanRowMap(readCols, models.DB.QueryRowContext(r.Context(), query, pkVal))
	if errors.Is(err, sql.ErrNoRows) {
		errorResponse(w, http.StatusNotFound, fmt.Sprintf("%s tidak ditemukan", t.DisplayName))
		return
	}
	if err != nil {
		handleDBError(w, "GetByID."+t.Name, err)
		return
	}

	response(w, http.StatusOK, map[string]interface{}{
		"status":  true,
		"message": fmt.Sprintf("Detail %s berhasil diambil", t.DisplayName),
		"data":    row,
	})
}

func (t *TableSpec) HandleCreate(w http.ResponseWriter, r *http.Request) {
	payload, ok := decodeJSONMap(w, r)
	if !ok {
		return
	}

	cols, vals, errMsg := validatePayload(t, payload, true)
	if errMsg != "" {
		errorResponse(w, http.StatusBadRequest, errMsg)
		return
	}

	quotedCols := make([]string, len(cols))
	placeholders := make([]string, len(cols))
	for i, c := range cols {
		quotedCols[i] = "`" + c + "`"
		placeholders[i] = "?"
	}

	query := fmt.Sprintf(
		"INSERT INTO `%s` (%s) VALUES (%s)",
		t.Name,
		strings.Join(quotedCols, ", "),
		strings.Join(placeholders, ", "),
	)

	res, err := models.DB.ExecContext(r.Context(), query, vals...)
	if err != nil {
		handleDBError(w, "Create."+t.Name, err)
		return
	}

	created := make(map[string]interface{}, len(cols)+1)
	colMap := t.columnMap()
	for i, c := range cols {
		if !colMap[c].WriteOnly {
			created[c] = vals[i]
		}
	}
	if t.AutoIncrement {
		if lastID, err := res.LastInsertId(); err == nil && lastID > 0 {
			created[t.PK] = lastID
		}
	}

	response(w, http.StatusCreated, map[string]interface{}{
		"status":  true,
		"message": fmt.Sprintf("%s berhasil ditambahkan", t.DisplayName),
		"data":    created,
	})
}

func (t *TableSpec) HandleUpdate(w http.ResponseWriter, r *http.Request) {
	rawID := strings.TrimPrefix(r.URL.Path, "/"+t.Name+"/")
	pkVal, errMsg := validatePKValue(t.pkSpec(), rawID)
	if errMsg != "" {
		errorResponse(w, http.StatusBadRequest, errMsg)
		return
	}

	payload, ok := decodeJSONMap(w, r)
	if !ok {
		return
	}

	cols, vals, errMsg := validatePayload(t, payload, false)
	if errMsg != "" {
		errorResponse(w, http.StatusBadRequest, errMsg)
		return
	}

	setParts := make([]string, len(cols))
	for i, c := range cols {
		setParts[i] = fmt.Sprintf("`%s` = ?", c)
	}
	vals = append(vals, pkVal)

	query := fmt.Sprintf("UPDATE `%s` SET %s WHERE `%s` = ?", t.Name, strings.Join(setParts, ", "), t.PK)
	res, err := models.DB.ExecContext(r.Context(), query, vals...)
	if err != nil {
		handleDBError(w, "Update."+t.Name, err)
		return
	}

	affected, err := res.RowsAffected()
	if err != nil {
		handleDBError(w, "UpdateRowsAffected."+t.Name, err)
		return
	}

	if affected == 0 {
		var exists int
		err := models.DB.QueryRowContext(
			r.Context(),
			fmt.Sprintf("SELECT 1 FROM `%s` WHERE `%s` = ?", t.Name, t.PK),
			pkVal,
		).Scan(&exists)
		if errors.Is(err, sql.ErrNoRows) {
			errorResponse(w, http.StatusNotFound, fmt.Sprintf("%s tidak ditemukan", t.DisplayName))
			return
		}
		if err != nil {
			handleDBError(w, "UpdateExists."+t.Name, err)
			return
		}
	}

	updated := make(map[string]interface{}, len(cols)+1)
	updated[t.PK] = pkVal
	colMap := t.columnMap()
	for i, c := range cols {
		if !colMap[c].WriteOnly {
			updated[c] = vals[i]
		}
	}

	response(w, http.StatusOK, map[string]interface{}{
		"status":  true,
		"message": fmt.Sprintf("%s berhasil diperbarui", t.DisplayName),
		"data":    updated,
	})
}

func (t *TableSpec) HandleDelete(w http.ResponseWriter, r *http.Request) {
	rawID := strings.TrimPrefix(r.URL.Path, "/"+t.Name+"/")
	pkVal, errMsg := validatePKValue(t.pkSpec(), rawID)
	if errMsg != "" {
		errorResponse(w, http.StatusBadRequest, errMsg)
		return
	}

	res, err := models.DB.ExecContext(
		r.Context(),
		fmt.Sprintf("DELETE FROM `%s` WHERE `%s` = ?", t.Name, t.PK),
		pkVal,
	)
	if err != nil {
		handleDBError(w, "Delete."+t.Name, err)
		return
	}

	affected, err := res.RowsAffected()
	if err != nil {
		handleDBError(w, "DeleteRowsAffected."+t.Name, err)
		return
	}
	if affected == 0 {
		errorResponse(w, http.StatusNotFound, fmt.Sprintf("%s tidak ditemukan", t.DisplayName))
		return
	}

	response(w, http.StatusOK, map[string]interface{}{
		"status":  true,
		"message": fmt.Sprintf("%s berhasil dihapus", t.DisplayName),
	})
}

type loginRequest struct {
	UserID   string `json:"userid"`
	Password string `json:"password"`
	PassSha1 string `json:"pass_sha1"`
}

func AuthLogin(w http.ResponseWriter, r *http.Request) {
	r.Body = http.MaxBytesReader(w, r.Body, maxRequestBodyBytes)
	defer r.Body.Close()

	var req loginRequest
	dec := json.NewDecoder(r.Body)
	dec.DisallowUnknownFields()
	if err := dec.Decode(&req); err != nil {
		errorResponse(w, http.StatusBadRequest, "Format JSON tidak valid")
		return
	}

	userID := strings.TrimSpace(req.UserID)
	hash := strings.ToLower(strings.TrimSpace(req.PassSha1))
	if hash == "" && req.Password != "" {
		sum := sha1.Sum([]byte(req.Password))
		hash = hex.EncodeToString(sum[:])
	}
	if userID == "" || hash == "" {
		errorResponse(w, http.StatusBadRequest, "userid dan password/pass_sha1 wajib diisi")
		return
	}

	var (
		uid        string
		nama       sql.NullString
		roleid     sql.NullInt64
		status     string
		aktif      string
		loginName  sql.NullString
		babsen     sql.NullInt64
		bperwalian sql.NullInt64
		bujian     int64
		dbHash     sql.NullString
	)

	err := models.DB.QueryRowContext(r.Context(), `
		SELECT userid, nama, roleid, status, aktif, login_name, babsen, bperwalian, bujian, pass_sha1
		FROM user
		WHERE userid = ?
	`, userID).Scan(&uid, &nama, &roleid, &status, &aktif, &loginName, &babsen, &bperwalian, &bujian, &dbHash)

	if errors.Is(err, sql.ErrNoRows) || !dbHash.Valid || strings.ToLower(strings.TrimSpace(dbHash.String)) != hash {
		errorResponse(w, http.StatusUnauthorized, "NPM atau Password salah")
		return
	}
	if err != nil {
		handleDBError(w, "AuthLogin", err)
		return
	}

	if strings.TrimSpace(status) != "1" || strings.TrimSpace(aktif) != "1" {
		errorResponse(w, http.StatusForbidden, "Akun pengguna tidak aktif")
		return
	}

	data := map[string]interface{}{
		"userid":     uid,
		"nama":       nullStrVal(nama),
		"roleid":     nullIntVal(roleid),
		"status":     status,
		"aktif":      aktif,
		"login_name": nullStrVal(loginName),
		"babsen":     nullIntVal(babsen),
		"bperwalian": nullIntVal(bperwalian),
		"bujian":     bujian,
	}

	response(w, http.StatusOK, map[string]interface{}{
		"status":  true,
		"message": "Login berhasil",
		"data":    data,
	})
}

func nullStrVal(v sql.NullString) interface{} {
	if !v.Valid {
		return nil
	}
	return v.String
}

func nullIntVal(v sql.NullInt64) interface{} {
	if !v.Valid {
		return nil
	}
	return v.Int64
}
