# ss — SSH 서버 선택 CLI

`~/.ssh/config`에 등록된 호스트를 **fzf**로 검색·선택해 SSH 접속하는 도구입니다. 최근 접속한 서버가 목록 상단에 표시됩니다.

---

### 공지

README.md 파일은 AI에 의해 생성된 문서입니다.

---

## 요구사항

- **bash** (macOS/Linux 기본 셸)
- **SSH** 및 `~/.ssh/config`에 정의된 호스트  
- **fzf**는 설치 스크립트에서 없을 경우 자동 설치됩니다.

---

## 설치

```bash
curl -fsSL https://raw.githubusercontent.com/dmnkx/ssh-cli/main/install.sh | bash
```

또는 저장소를 클론한 뒤:

```bash
./install.sh
```

설치 시 다음이 수행됩니다.

1. fzf가 없으면 자동 설치 (macOS: Homebrew / Linux: apt, dnf, pacman)
2. 저장소를 `~/.ss-tool`에 클론
3. `~/bin/ss`에 실행 파일 심볼릭 링크 생성
4. 사용 중인 셸(zsh/bash/fish) 설정에 `$HOME/bin` PATH 추가

설치 후 터미널을 다시 열거나 다음을 실행하세요.

```bash
source ~/.zshrc   # zsh
source ~/.bashrc  # bash
```

---

## 사용법

### 기본 사용

```bash
ss
```

실행하면:

1. `~/.ssh/config`와 `~/.ssh/config.d/*`에서 **Host** 목록을 읽습니다.
2. **fzf** 선택 화면이 열립니다.
3. 검색어 입력으로 호스트를 필터링할 수 있습니다.
4. **Enter**로 선택한 호스트에 SSH 접속합니다.
5. **ESC**로 선택 없이 종료합니다.

선택한 호스트의 SSH 설정은 오른쪽 **미리보기** 창에 표시됩니다.

### 업데이트

도구만 최신 버전으로 갱신하려면:

```bash
ss update
```

`~/.ss-tool` 저장소를 `git pull`하여 최신 `ss` 스크립트를 적용합니다.

---

## SSH 설정

`ss`는 다음 경로의 설정에서 **Host** 블록을 읽습니다.

| 경로 | 설명 |
|------|------|
| `~/.ssh/config` | 기본 SSH 설정 |
| `~/.ssh/config.d/*` | config.d 아래 모든 파일 |

와일드카드 `Host *`는 목록에서 제외됩니다.

### config.d만 쓰고 싶을 때 (Include 필수)

호스트를 `~/.ssh/config.d/` 폴더 안에만 두고 `ss`로 골라서 접속하려면, **SSH가 이 파일들을 읽을 수 있도록** `~/.ssh/config`에 `Include`가 있어야 합니다. Include가 없으면 `ssh 호스트이름` 실행 시 해당 호스트를 찾지 못합니다.

**1. `~/.ssh/config`에 한 줄 추가**

```
Include ~/.ssh/config.d/*
```

기본 설정만 두고, 실제 호스트는 config.d에 두고 싶다면 예시는 아래처럼 두면 됩니다.

```
# 공통 설정만 두고, 호스트 목록은 config.d로 분리
Include ~/.ssh/config.d/*
```

**2. config.d에 호스트 정의**

`~/.ssh/config.d/` 디렉터리를 만들고, 그 안에 호스트별/프로젝트별로 파일을 나눕니다.

```bash
mkdir -p ~/.ssh/config.d
```

예: `~/.ssh/config.d/servers`

```
Host myserver
    HostName 192.168.1.100
    User deploy
    Port 22
    IdentityFile ~/.ssh/id_ed25519

Host staging
    HostName staging.example.com
    User ubuntu
```

이렇게 하면 `ss` 목록에는 config.d에서 읽은 `myserver`, `staging` 등이 나오고, 선택 시 `ssh`가 이 설정을 그대로 사용합니다.  
`~/.ssh/config`에는 **반드시** `Include ~/.ssh/config.d/*`가 있어야 합니다.

---

## 접속 기록 (최근 사용)

- **파일**: `~/.ssh/ss_history`
- **동작**: 접속할 때마다 해당 Host가 기록되고, 최근 접속한 호스트가 fzf 목록 **맨 위**에 올라갑니다.
- **개수**: 최근 50개까지 유지됩니다.

---

## 키보드 / UI

| 동작 | 설명 |
|------|------|
| **입력** | 호스트 이름 검색 (퍼지 매칭) |
| **Enter** | 선택한 호스트로 SSH 접속 |
| **ESC** | 선택 취소 후 종료 |
| **↑/↓** | 목록 이동 |
| **Tab** | 다중 선택 없음 (단일 선택만 지원) |

---

## 문제 해결

### `ss: command not found`

- `~/bin`이 PATH에 있는지 확인하세요.
  ```bash
  echo $PATH | tr ':' '\n' | grep -E 'bin|ss'
  ```
- 없다면 셸 설정 파일에 다음을 추가한 뒤 셸을 다시 로드하세요.
  ```bash
  export PATH="$HOME/bin:$PATH"
  ```

### `No hosts found`

- `~/.ssh/config`(또는 `~/.ssh/config.d/*`)에 `Host 이름` 형태로 최소 하나의 호스트가 있어야 합니다.
- 파일 권한이 읽기 가능한지 확인하세요. (`chmod 600 ~/.ssh/config`)

### 설치 경로를 바꾸고 싶을 때

- 기본 설치 경로는 `~/.ss-tool`입니다. 다른 경로에 두려면 `install.sh`의 `INSTALL_DIR`을 수정한 뒤 설치 스크립트를 다시 실행하면 됩니다.

---

## 라이선스

이 프로젝트의 라이선스는 저장소에 명시된 것을 따릅니다.

