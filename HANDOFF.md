# BankMode 작업 인계

## 현재 배포 상태

- 최신 공개 릴리스는 `v1.0.2`이고, `1.0.3`을 준비 중입니다(태그와 웹스토어 업로드 전). 1.0.3은 PC 앱 수정이며 확장은 버전 번호만 바뀌었습니다.
- Chrome Web Store 화면에서 아직 `검토 대기 중`입니다. 자동 게시가 꺼져 있어 승인 후 수동 게시가 필요합니다.
- 공개 개인정보처리방침: https://dgkim0996-crypto.github.io/bank-plugin/privacy-policy.html
- 공개 릴리스: https://github.com/dgkim0996-crypto/bank-plugin/releases/tag/v1.0.2

## 이번 턴 변경

- `.github/workflows/ci.yml`과 분류기·배포 검사 스크립트를 추가했습니다.
- `test-host.ps1`에서 개발용/스토어용 확장 ID를 지정할 수 있게 했습니다.
- `.github/workflows/release.yml`에 선택적 SSL.com eSigner CKA 서명을 추가했습니다. SSL.com CKA v1.1.2 ZIP을 SHA-256 digest로 확인하고, PFX 서명과 eSigner 동시 설정을 거부합니다. eSigner 비밀값이 없으면 기존 미서명 경로가 유지됩니다.
- eSigner 자동화에는 인증서 발급·eSigner 등록과 GitHub secrets 설정이 필요합니다. 현재 SSL.com CKA 무인 자동화 안내상 OV/EV 코드 서명이 전제이며, IV 개인용 가격만 보고 자동화 가능하다고 판단하면 안 됩니다.
- 아직 코드 서명 인증서를 구매하거나 GitHub secrets를 설정하지 않았습니다.

## 검증 결과

- `build-dist.ps1` 성공. 설치 파일과 v1.0.2 확장 ZIP이 생성되었습니다.
- 분류기 검사 6개 통과.
- 배포 패키지 검사 통과: v1.0.2, 사이트 8개, ZIP 항목 11개.
- Native Messaging `status` 조회가 개발 ID와 스토어 ID 모두 통과했습니다. 현재 PC 상태를 읽기만 했습니다.
- eSigner 워크플로의 내장 PowerShell 블록 6개 구문 검사 통과.
- `git diff --check` 통과. Git의 LF/CRLF 정규화 경고만 있습니다.
- GitHub의 기존 v1.0.2 Windows release와 Pages workflow 실행은 성공했습니다. [Windows release run](https://github.com/dgkim0996-crypto/bank-plugin/actions/runs/40427497941)
- 새 `.github/workflows/ci.yml`은 로컬 변경이라 GitHub에서 실행되지 않았습니다.
- eSigner 자격 증명 및 인증서가 없어 실제 서명은 확인하지 않았습니다.

## 남은 단계

1. 로컬 CI 및 eSigner workflow 변경을 검토하고 커밋/푸시하거나 PR을 열어 원격 CI를 실행합니다.
2. Chrome Web Store 심사 승인 후 수동으로 v1.0.2를 게시합니다.
3. eSigner를 쓰려면 OV/EV 발급 적격성과 비용을 확인한 뒤 인증서 발급·등록 및 GitHub secrets를 설정하고 테스트 릴리스를 서명 검증합니다.

## 작업 폴더

`C:\Dev\스터디\BankMode`
