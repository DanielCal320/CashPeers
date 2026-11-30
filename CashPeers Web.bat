@echo off
title Servidor CashPeers Web
cd /d "%~dp0\cashpeers-web"
start "" "http://localhost:3000"
npm run dev