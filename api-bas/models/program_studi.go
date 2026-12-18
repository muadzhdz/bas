package models

type ProgramStudi struct {
	KdProgstudi   string  `json:"kd_progstudi"`
	NamaProgstudi string  `json:"nama_progstudi"`
	NameProgstudi string  `json:"name_progstudi"`
	NamaSingkat   *string `json:"nama_singkat"`
	KdFakultas    *string `json:"kd_fakultas"`
	KdProdiNpm    *string `json:"kd_prodi_npm"`
	KodeS1        *string `json:"kode_S1"`
	KodeD3        *string `json:"kode_D3"`
	IDProdiFeeder *string `json:"id_prodi_feeder"`
}
