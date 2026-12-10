<%--
  CENAMEP theme overrides (visual only).
  Brand colors and look taken from the CENAMEP SENAITE LIMS pages:
  black #231F20, yellow #FFD400, white surfaces, condensed bold headings.
  Included last by theme.css.dsp, so these rules win over the iceblue_c base.
--%>
:root {
	--cen-negro: #231F20;
	--cen-amarillo: #FFD400;
	--cen-amarillo-hover: #f2c900;
	--cen-amarillo-suave: #fff6c2;
	--cen-gris: #6b6b6b;
	--cen-borde: #e3e3e3;
	--cen-fondo: #f4f4f4;
	--cen-titulo-font: "Barlow Condensed", "Arial Narrow", "Source Sans 3", "Segoe UI", sans-serif;

	--zk-color-primary: #231F20;
	--zk-body-background-color: var(--cen-fondo);
	--zk-body-text-color: #231F20;

	--zk-toolbar-button-checked-color: #231F20;
	--zk-toolbar-button-checked-background-color: var(--cen-amarillo);
	--zk-toolbar-button-focus-text-color: #231F20;
	--zk-toolbar-button-focus-background-color: var(--cen-amarillo);
	--zk-toolbar-depressed-border-color: #c9a600;
	--zk-toolbar-depressed-background-color: var(--cen-amarillo-suave);

	--zk-adwindow-status-background-color: #fafafa;
	--zk-appmenu-link-hover-background-color: var(--cen-amarillo-suave);
	--zk-appmenu-highlight-background-color: var(--cen-amarillo);

	--zk-borderlayout-collapsed-background-color: var(--cen-amarillo-suave);
	--zk-borderlayout-splitter-background-color: #ffffff;

	--zk-button-os-hover-color: #231F20;
	--zk-button-os-hover-background-color: var(--cen-amarillo);

	--zk-desktop-header-background-color: #ffffff;
	--zk-desktop-header-border-color: var(--cen-borde);
	--zk-desktop-header-hover-background-color: var(--cen-amarillo-suave);
	--zk-desktop-column-background-color: #fafafa;

	--zk-field-editor-action-hover-background-color: var(--cen-amarillo);
	--zk-field-editor-button-hover-icon-color: #231F20;
	--zk-field-editor-chosenbox-focus-background-color: #fffbe0;
	--zk-input-element-focus-background-color: #fffbe0;
	--zk-input-element-hover-background-color: var(--cen-amarillo);
	--zk-input-element-hover-icon-color: #231F20;
	--zk-input-element-checkbox-focus-border-color: #231F20;
	--zk-input-element-checkbox-focus-color: var(--cen-amarillo);

	--zk-gadget-recent-item-hover-background-color: var(--cen-amarillo-suave);
	--zk-grid-header-background-color: #f1f1f1;
	--zk-grid-highlight-background-color: #fff6c2;
	--zk-grid-sort-active-background-color: #ffeb85;
	--zk-group-header-text-color: #231F20;

	--zk-login-window-background-color: var(--cen-fondo);
	--zk-login-box-background-color: #ffffff;
	--zk-login-header-text-color: #231F20;
	--zk-login-label-color: #231F20;

	--zk-window-dialog-footer-background-color: #fafafa;
	--zk-window-quickform-current-row-border-color: var(--cen-amarillo);
	--zk-form-status-border-color: var(--cen-borde);
}


<%-- ================= Login (zul/login/login.zul) ================= --%>
.cen-login-window,
.cen-login-window .z-center-body {
	background-color: var(--cen-fondo) !important;
}

.cen-login-card {
	display: flex;
	align-items: stretch;
	max-width: 980px;
	width: calc(100vw - 40px);
	margin: 24px auto;
	border-radius: 14px;
	overflow: hidden;
	background: #fff;
	border: 1px solid var(--cen-borde);
	box-shadow: 0 18px 50px rgba(35,31,32,.12);
}

<%-- left: brand panel --%>
.cen-marca {
	position: relative;
	flex: 1.05 1 0;
	min-width: 0;
	min-height: 520px;
	box-sizing: border-box;
	padding: 48px 84px 40px 44px;
	display: flex;
	flex-direction: column;
	background: var(--cen-negro);
	color: #fff;
}
<%-- yellow measuring rule, like the logo --%>
.cen-regla {
	position: absolute;
	top: 28px; bottom: 28px; right: 26px; width: 30px;
	background:
		repeating-linear-gradient(to bottom, var(--cen-amarillo) 0 2px, transparent 2px 60px) right top / 30px 100% no-repeat,
		repeating-linear-gradient(to bottom, var(--cen-amarillo) 0 2px, transparent 2px 12px) right top / 14px 100% no-repeat;
}
.cen-eyebrow { font-size: .78rem; font-weight: 600; letter-spacing: .14em; text-transform: uppercase; color: var(--cen-amarillo); }
.cen-marca .cen-titulo { margin: 18px 0 0; font-family: var(--cen-titulo-font); font-size: 3.4rem; font-weight: 700; line-height: 1; letter-spacing: .01em; color: #fff; }
.cen-marca .cen-titulo span { color: var(--cen-amarillo); }
.cen-marca .cen-texto { max-width: 34ch; margin: 18px 0 0; font-size: 1.02rem; line-height: 1.45; color: rgba(255,255,255,.78); }
.cen-marca .cen-lista { list-style: none; margin: 26px 0 0; padding: 0; font-size: .95rem; color: rgba(255,255,255,.86); }
.cen-marca .cen-lista li { display: flex; align-items: center; gap: 10px; padding: 6px 0; }
.cen-marca .cen-lista li::before { content: ""; flex: none; width: 14px; height: 3px; background: var(--cen-amarillo); }
.cen-info { margin-top: auto; }
.cen-info .loginInfoBox,
.cen-info .versionInfoBox {
	margin: 16px 0 0 !important;
	border: 1px solid rgba(255,255,255,.12);
	border-radius: 8px !important;
	background: rgba(255,255,255,.06) !important;
	color: rgba(255,255,255,.8);
}
.cen-info a { color: var(--cen-amarillo); }
.cen-pie { padding-top: 28px; font-size: .78rem; color: rgba(255,255,255,.55); }

<%-- right: login / role / password panels (LoginWindow) --%>
.cen-form {
	flex: 1 1 0;
	min-width: 0;
	box-sizing: border-box;
	padding: 32px 36px 24px;
	display: flex;
	flex-direction: column;
	justify-content: center;
	background: #fff;
}
.cen-form .z-window,
.cen-form .z-window-content {
	padding: 0 !important;
	border: 0 !important;
	background: transparent !important;
	box-shadow: none !important;
}
.cen-form form { position: relative; }
.cen-form .login-box-header,
.cen-form .login-box-body,
.cen-form .login-box-footer {
	width: 100% !important;
	padding-left: 0 !important;
	padding-right: 0 !important;
	border-radius: 0 !important;
	background: transparent !important;
}
<%-- the logo is the first row of the body table; show the title under it, as SENAITE does --%>
.cen-form .login-box-header {
	position: absolute;
	top: 128px; left: 0; right: 0;
	height: auto !important;
	padding-top: 0 !important;
	text-align: center;
}
.cen-form .login-box-header-txt {
	padding: 4px 0 14px !important;
	font-family: var(--cen-titulo-font);
	font-size: 1.7rem !important;
	font-weight: 700 !important;
	text-align: center !important;
	color: var(--cen-negro) !important;
}
.cen-form td.login-box-header-logo { padding-bottom: 60px !important; text-align: center; }
.cen-form td.login-box-header-logo img { width: auto !important; height: 118px !important; }

<%-- labels above full-width fields --%>
.cen-form table.login-box-body { width: 100% !important; }
.cen-form .login-box-body tr { display: flex; flex-direction: column; margin-bottom: 10px; }
.cen-form .login-box-body tr:first-child { margin-bottom: 0; }
.cen-form td.login-label { width: 100% !important; padding: 0 0 4px !important; text-align: left !important; }
.cen-form td.login-label .z-label { font-weight: 600; color: var(--cen-negro); }
.cen-form td.login-field { width: 100% !important; padding: 0 !important; }
.cen-form .login-field .z-combobox { width: 100% !important; }
.cen-form .login-field input:not([type="checkbox"]) {
	box-sizing: border-box;
	width: 100% !important;
	height: 40px !important;
	padding: 0 10px !important;
	border: 1px solid #d6d6d6 !important;
	border-radius: 6px !important;
	background: #fff !important;
	font-size: 14px !important;
}
.cen-form .login-field .z-combobox-input { border-radius: 6px 0 0 6px !important; }
.cen-form .login-field .z-combobox-button { height: 40px !important; line-height: 38px; border-radius: 0 6px 6px 0; }
.cen-form .login-field input:focus {
	border-color: var(--cen-negro) !important;
	box-shadow: 0 0 0 3px rgba(255,212,0,.55) !important;
}
.cen-form .login-field .z-checkbox { margin: 2px 0; }

<%-- footer: wide OK button, small Help button --%>
.cen-form .login-box-footer { height: auto !important; padding-bottom: 6px !important; }
.cen-form .login-box-footer .confirm-panel {
	width: 100% !important;
	margin: 0 !important;
	padding-top: 14px !important;
}
.cen-form .confirm-panel-left,
.cen-form .confirm-panel-center { display: none !important; }
.cen-form .confirm-panel-right { display: flex !important; float: none !important; width: 100% !important; gap: 10px; }
.cen-form .confirm-panel-right > .z-hlayout-inner { margin: 0 !important; padding: 0 !important; }
.cen-form .confirm-panel-right > .z-hlayout-inner:first-child { flex: 1 1 auto; }
.cen-form .login-btn { height: 46px; min-width: 96px; }
.cen-form .btn-ok { width: 100% !important; font-size: 15px !important; }

@media (max-width: 820px) {
	.cen-login-card { flex-direction: column; width: calc(100vw - 32px); margin: 16px auto; }
	.cen-marca { min-height: 0; padding: 28px 70px 28px 24px; }
	.cen-marca .cen-titulo { font-size: 2.4rem; }
	.cen-lista, .cen-pie, .cen-info { display: none; }
	.cen-form { padding: 28px 24px 22px; }
}

<%-- ================= Buttons ================= --%>
.btn-ok,
.login-btn {
	border: 0 !important;
	border-radius: 8px !important;
	background: var(--cen-amarillo) !important;
	color: var(--cen-negro) !important;
	font-weight: 700 !important;
	box-shadow: none !important;
}
.btn-ok:hover,
.login-btn:hover { background: var(--cen-amarillo-hover) !important; }
.btn-ok [class*="z-icon-"],
.login-btn [class*="z-icon-"] { color: var(--cen-negro) !important; }
<%-- secondary button on the login panels --%>
.login-btn.btn-help {
	border: 1px solid #d6d6d6 !important;
	background: #fff !important;
	font-weight: 600 !important;
}
.login-btn.btn-help:hover { border-color: var(--cen-negro) !important; background: var(--cen-amarillo-suave) !important; }
.z-button:focus-visible { outline: 3px solid var(--cen-negro); outline-offset: 1px; }

<%-- ================= Desktop header (zul/desktop/header.zul) ================= --%>
.desktop-header {
	box-sizing: border-box;
	border-bottom: 4px solid var(--cen-amarillo) !important;
	background-color: #fff !important;
}
.desktop-header .cen-header-logo { width: auto !important; height: 34px !important; margin: 0 6px 0 4px; }
.cen-header-brand,
.cen-header-brand span {
	font-family: var(--cen-titulo-font);
	font-size: 22px !important;
	font-weight: 700;
	line-height: 1;
	letter-spacing: .01em;
	white-space: nowrap;
	color: var(--cen-negro);
}
.cen-header-brand { margin-right: 14px; }
.cen-header-brand span { border-bottom: 3px solid var(--cen-amarillo); }
.desktop-header.mobile .cen-header-brand { display: none; }
.desktop-header .z-button {
	border-color: var(--cen-negro) !important;
	background: var(--cen-negro) !important;
	color: var(--cen-amarillo) !important;
}
.desktop-header .z-button [class*="z-icon-"] { color: var(--cen-amarillo) !important; }
.desktop-header-username { font-weight: 600; }
.desktop-header .link .z-toolbarbutton-content { color: var(--cen-negro) !important; }
.desktop-header .link:hover .z-toolbarbutton-content {
	text-decoration: underline 2px var(--cen-amarillo);
}

<%-- ================= Side menu column (like the SENAITE sidebar) ================= --%>
.desktop-left-column,
.desktop-left-column .z-west-body {
	background-color: var(--cen-negro) !important;
}
.desktop-left-column { border-right: 4px solid var(--cen-amarillo) !important; }

<%-- ================= Dashboard panels ================= --%>
.dashboard-widget {
	border: 1px solid var(--cen-borde) !important;
	border-radius: 8px !important;
	overflow: hidden;
}
.dashboard-widget > .z-panel-head,
.dashboard-widget > .z-panel-head .z-panel-header {
	background: #fff !important;
}
.dashboard-widget > .z-panel-head { border-bottom: 3px solid var(--cen-amarillo) !important; }
.dashboard-widget > .z-panel-head .z-caption-content {
	font-weight: 600;
	color: var(--cen-negro) !important;
}
.dashboard-widget > .z-panel-head .z-panel-icon { color: var(--cen-gris) !important; }
.dashboard-widget > .z-panel-head .z-panel-icon:hover { color: var(--cen-negro) !important; }

<%-- ================= Tabs ================= --%>
.desktop-tabbox .z-tab-selected { border-bottom: 3px solid var(--cen-amarillo) !important; }
.desktop-tabbox .z-tab-selected .z-tab-text { font-weight: 600; color: var(--cen-negro) !important; }
