; Kill UI + backend before install/uninstall (backend locks resources/*.exe).
; AI-client registration runs via the vendored mcp-clients.nsh include below
; (canonical: mcp-central-docs/scripts/nsis/mcp-clients.nsh).
!define MCP_REG_NAME "universal-actuator-mcp"
!define MCP_REG_EXE "universal-actuator-mcp-backend.exe"
!include "${__FILEDIR__}\mcp-clients.nsh"
!macro KillUniversalActuatorMcpFleetProcesses
  DetailPrint "Stopping universal-actuator-mcp processes..."
  ExecWait 'taskkill /F /IM universal-actuator-mcp-backend.exe /T' $0
  ExecWait 'taskkill /F /IM universal-actuator-mcp-native.exe /T' $0
  !if "${INSTALLMODE}" == "currentUser"
    nsis_tauri_utils::KillProcessCurrentUser "universal-actuator-mcp-backend.exe"
    Pop $0
    nsis_tauri_utils::KillProcessCurrentUser "universal-actuator-mcp-native.exe"
    Pop $0
  !else
    nsis_tauri_utils::KillProcess "universal-actuator-mcp-backend.exe"
    Pop $0
    nsis_tauri_utils::KillProcess "universal-actuator-mcp-native.exe"
    Pop $0
  !endif
  Sleep 2000
!macroend

!macro NSIS_HOOK_PREINSTALL
  !insertmacro KillUniversalActuatorMcpFleetProcesses
!macroend

!macro NSIS_HOOK_PREUNINSTALL
  !insertmacro KillUniversalActuatorMcpFleetProcesses
!macroend

!macro NSIS_HOOK_POSTINSTALL
  IfFileExists "$INSTDIR\resources\install-mcp-clients.ps1" 0 mcp_hook_done
    DetailPrint "Optional: register universal-actuator-mcp in Cursor / Claude Desktop"
    ExecWait 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$INSTDIR\resources\install-mcp-clients.ps1" -Interactive'
  mcp_hook_done:
!macroend