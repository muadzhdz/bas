## Ringkasan Perubahan
Jelaskan secara singkat perubahan dalam Pull Request ini (sertakan nomor PR/Issue terkait jika ada, mis. `Terkait #...`).

## Tipe Perubahan
- [ ] Bug fix
- [ ] New feature
- [ ] Refactoring / Chore
- [ ] Documentation
- [ ] CI / Testing

## Checklist Verifikasi
- [ ] `dart format --output=none --set-exit-if-changed lib test` lolos.
- [ ] `flutter analyze --no-fatal-infos` tanpa error.
- [ ] `flutter test` lulus 100% (offline/deterministik).
- [ ] Jika menyentuh `api-bas/`: `gofmt`, `go vet ./...`, dan `go test ./...` lolos.
- [ ] `STATUS.md` diperbarui jika menyelesaikan milestone/tugas mingguan.
