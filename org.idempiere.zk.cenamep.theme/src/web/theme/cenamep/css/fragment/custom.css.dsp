<%--
  CENAMEP theme overrides (visual only).
  Brand colors and look taken from the CENAMEP SENAITE LIMS pages:
  black #231F20, yellow #FFD400, white surfaces, condensed bold headings.
  Included last by theme.css.dsp, so these rules win over the iceblue_c base.
--%>
:root {
	--cen-negro: #231F20;
	--cen-negro-2: #161314;
	--cen-gris-oscuro: #4d4748;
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

<%-- ================= Login ================= --%>
.cen-login-window,
.cen-login-window > .z-borderlayout-center,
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
	background: #ffffff;
	border: 1px solid var(--cen-borde);
	box-shadow: 0 18px 50px rgba(35,31,32,.12);
}

.cen-marca {
	position: relative;
	flex: 1.05 1 0;
	min-width: 0;
	min-height: 520px;
	box-sizing: border-box;
	background: var(--cen-negro);
	color: #fff;
	padding: 48px 84px 40px 44px;
	display: flex;
	flex-direction: column;
}
<%-- yellow measuring rule, like the logo --%>
.cen-regla {
	position: absolute;
	top: 28px; bottom: 28px; right: 26px; width: 30px;
	background:
		repeating-linear-gradient(to bottom, var(--cen-amarillo) 0 2px, transparent 2px 60px) right top / 30px 100% no-repeat,
		repeating-linear-gradient(to bottom, var(--cen-amarillo) 0 2px, transparent 2px 12px) right top / 14px 100% no-repeat;
}
.cen-marca .cen-eyebrow {
	position: relative;
	font-size: .78rem; letter-spacing: .14em; text-transform: uppercase;
	color: var(--cen-amarillo); font-weight: 600;
}
.cen-marca .cen-titulo {
	font-family: var(--cen-titulo-font); font-weight: 700;
	font-size: 3.4rem; line-height: 1; margin: 18px 0 0; letter-spacing: .01em; color: #fff;
}
.cen-marca .cen-titulo span { color: var(--cen-amarillo); }
.cen-marca .cen-texto { line-height: 1.45; margin: 18px 0 0; color: rgba(255,255,255,.78); font-size: 1.02rem; max-width: 34ch; }
.cen-marca .cen-lista { list-style: none; padding: 0; margin: 26px 0 0; color: rgba(255,255,255,.86); font-size: .95rem; }
.cen-marca .cen-lista li { display: flex; align-items: center; gap: 10px; padding: 6px 0; }
.cen-marca .cen-lista li::before { content: ""; width: 14px; height: 3px; background: var(--cen-amarillo); flex: none; }
.cen-marca .cen-pie { padding-top: 28px; font-size: .78rem; color: rgba(255,255,255,.55); }
.cen-marca .cen-info { margin-top: auto; }
.cen-marca .cen-info .loginInfoBox,
.cen-marca .cen-info .versionInfoBox {
	background: rgba(255,255,255,.06) !important;
	border: 1px solid rgba(255,255,255,.12);
	border-radius: 8px !important;
	color: rgba(255,255,255,.8);
	margin: 16px 0 0 !important;
}
.cen-marca .cen-info a { color: var(--cen-amarillo); }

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

<%-- the login / role / password panels live inside .cen-form --%>
.cen-form .z-window,
.cen-form .z-window-content {
	background: transparent !important;
	border: 0 !important;
	box-shadow: none !important;
	padding: 0 !important;
}
.cen-form .login-box-header,
.cen-form .login-box-body,
.cen-form .login-box-footer {
	width: 100% !important;
	background: transparent !important;
	border-radius: 0 !important;
	padding-left: 0 !important;
	padding-right: 0 !important;
}
.cen-form .login-box-header { padding-top: 0 !important; text-align: center; }
.cen-form .login-box-header-logo { padding-bottom: 12px !important; }
.cen-form .login-box-header-logo img,
.cen-form .login-box-header img {
	height: 118px !important;
	width: auto !important;
}
.cen-form .login-box-header-txt {
	font-family: var(--cen-titulo-font);
	font-weight: 700 !important;
	font-size: 1.7rem !important;
	color: var(--cen-negro) !important;
	text-align: center !important;
	padding: 4px 0 14px !important;
}
.cen-form .login-box-body > table,
.cen-form .login-box-body .z-grid,
.cen-form .login-box-body table { width: 100% !important; }
.cen-form .login-label {
	color: var(--cen-negro);
	font-weight: 600;
}
.cen-form .login-label .z-label { font-weight: 600; color: var(--cen-negro); }
.cen-form .login-field input:not([type="checkbox"]),
.cen-form .login-field .z-combobox-input {
	width: 100% !important;
	height: 40px !important;
	box-sizing: border-box;
	border: 1px solid #d6d6d6 !important;
	border-radius: 6px !important;
	font-size: 14px !important;
	padding: 0 10px !important;
	background: #fff !important;
}
.cen-form .login-field .z-combobox { width: 100% !important; }
.cen-form .login-field .z-combobox-input { border-radius: 6px 0 0 6px !important; }
.cen-form .login-field .z-combobox-button { height: 40px !important; line-height: 38px; border-radius: 0 6px 6px 0; }
.cen-form .login-field input:focus,
.cen-form .login-field .z-combobox-input:focus {
	border-color: var(--cen-negro) !important;
	box-shadow: 0 0 0 3px rgba(255,212,0,.55) !important;
	background: #fff !important;
}
.cen-form .login-box-footer {
	height: auto !important;
	padding-bottom: 6px !important;
}
.cen-form .login-box-footer-pnl,
.cen-form .login-box-footer .confirm-panel {
	width: 100% !important;
	margin: 0 !important;
	padding-top: 14px !important;
}

<%-- logo first, then the panel title (like SENAITE: logo, "Iniciar sesión") --%>
.cen-form form { position: relative; }
.cen-form .login-box-header {
	position: absolute;
	top: 128px; left: 0; right: 0;
	height: auto !important;
}
.cen-form td.login-box-header-logo { padding-bottom: 60px !important; text-align: center; }
<%-- labels above inputs, full width --%>
.cen-form .login-box-body tr { display: flex; flex-direction: column; margin-bottom: 10px; }
.cen-form .login-box-body tr:first-child { margin-bottom: 0; }
.cen-form td.login-label { width: 100% !important; text-align: left !important; padding: 0 0 4px !important; }
.cen-form td.login-field { width: 100% !important; padding: 0 !important; }
.cen-form td.login-label:empty, .cen-form td.login-label .z-label:empty { display: none; }
.cen-form .login-field .z-checkbox { margin: 2px 0; }
.cen-form .login-field .z-checkbox-content { color: var(--cen-negro); }
.cen-form .login-box-footer .confirm-panel-left,
.cen-form .login-box-footer .confirm-panel-center { display: none !important; }
.cen-form .login-box-footer .confirm-panel-right { display: flex !important; width: 100% !important; gap: 10px; float: none !important; }
.cen-form .login-box-footer .confirm-panel-right > .z-hlayout-inner { padding: 0 !important; margin: 0 !important; }
.cen-form .login-box-footer .confirm-panel-right > .z-hlayout-inner:first-child { flex: 1 1 auto; }
.cen-form .login-box-footer .btn-ok { width: 100% !important; height: 46px; font-size: 15px !important; }
.cen-form .login-box-footer .btn-help { height: 46px; min-width: 96px; }

@media (max-width: 820px) {
	.cen-login-card { flex-direction: column; width: calc(100vw - 32px); margin: 16px auto; }
	.cen-marca { min-height: 0; padding: 28px 70px 28px 24px; }
	.cen-marca .cen-titulo { font-size: 2.4rem; }
	.cen-marca .cen-lista, .cen-marca .cen-pie, .cen-marca .cen-info { display: none; }
	.cen-form { padding: 28px 24px 22px; }
}

<%-- ================= Buttons ================= --%>
.login-btn:not(.btn-help),
.btn-ok,
.z-button.btn-ok {
	background: var(--cen-amarillo) !important;
	color: var(--cen-negro) !important;
	border: 0 !important;
	border-radius: 8px !important;
	font-weight: 700 !important;
	box-shadow: none !important;
}
.login-btn:not(.btn-help):hover, .btn-ok:hover { background: var(--cen-amarillo-hover) !important; }
.login-btn.btn-help {
	background: #fff !important;
	color: var(--cen-negro) !important;
	border: 1px solid #d6d6d6 !important;
	border-radius: 8px !important;
	font-weight: 600 !important;
	box-shadow: none !important;
}
.login-btn.btn-help:hover { border-color: var(--cen-negro) !important; background: var(--cen-amarillo-suave) !important; }
.login-btn [class*="z-icon-"], .btn-ok [class*="z-icon-"] { color: var(--cen-negro) !important; }
.cen-form .login-btn { min-height: 40px; min-width: 120px; }

.z-button:not(.btn-ok):not(.login-btn):hover {
	background-color: var(--cen-amarillo-suave);
	border-color: #c9a600;
	color: var(--cen-negro);
}
.z-button:focus-visible { outline: 3px solid var(--cen-negro); outline-offset: 1px; }

<%-- ================= Desktop header ================= --%>
.desktop-header {
	background-color: #ffffff !important;
	border-bottom: 4px solid var(--cen-amarillo) !important;
	box-sizing: border-box;
}
.desktop-header .cen-header-logo,
.desktop-header-left img.z-image {
	height: 34px !important;
	width: auto !important;
	margin: 0 6px 0 4px;
}
.cen-header-brand {
	font-family: var(--cen-titulo-font);
	font-weight: 700;
	font-size: 22px !important;
	line-height: 1;
	color: var(--cen-negro);
	white-space: nowrap;
	margin-right: 14px;
	letter-spacing: .01em;
}
.cen-header-brand span {
	font-size: 22px !important;
	border-bottom: 3px solid var(--cen-amarillo);
}
.desktop-header.mobile .cen-header-brand { display: none; }
.desktop-header #menuButton,
.desktop-header .z-button {
	background: var(--cen-negro) !important;
	color: var(--cen-amarillo) !important;
	border-color: var(--cen-negro) !important;
}
.desktop-header .z-button [class*="z-icon-"] { color: var(--cen-amarillo) !important; }
.desktop-header-username { font-weight: 600; color: var(--cen-negro); }
.desktop-header .link,
.desktop-header .link .z-toolbarbutton-content { color: var(--cen-negro) !important; }
.desktop-header .link:hover .z-toolbarbutton-content { color: #000 !important; text-decoration: underline; text-decoration-color: var(--cen-amarillo); text-decoration-thickness: 2px; }

<%-- ================= Side columns / dashboard panels ================= --%>
.desktop-left-column,
.desktop-right-column {
	background-color: var(--cen-negro) !important;
}
.desktop-left-column .z-west-body,
.desktop-left-column .z-east-body,
.desktop-right-column .z-east-body,
.desktop-right-column .z-west-body { background-color: var(--cen-negro) !important; }
.desktop-left-column { border-right: 4px solid var(--cen-amarillo) !important; }

.dashboard-widget > .z-panel-head,
.dashboard-widget .z-panel-head {
	background: var(--cen-negro) !important;
	border-bottom: 2px solid var(--cen-amarillo) !important;
}
.dashboard-widget .z-panel-head .z-panel-header,
.dashboard-widget .z-panel-head .z-caption-content,
.dashboard-widget .z-panel-head .z-panel-header .z-label {
	color: #ffffff !important;
	font-weight: 600;
}
.dashboard-widget .z-panel-head [class*="z-icon-"],
.dashboard-widget .z-panel-head .z-panel-icon { color: var(--cen-amarillo) !important; }
.dashboard-widget {
	border-radius: 8px !important;
	overflow: hidden;
	border: 1px solid var(--cen-borde) !important;
}

<%-- ================= Tabs ================= --%>
.desktop-tabbox .z-tab-selected,
.desktop-tabbox .z-tab.z-tab-selected {
	border-bottom: 3px solid var(--cen-amarillo) !important;
}
.desktop-tabbox .z-tab-selected .z-tab-text { color: var(--cen-negro) !important; font-weight: 600; }
.adwindow-detailpane .z-tab-selected,
.adwindow .z-tab-selected { border-bottom-color: var(--cen-amarillo) !important; }

<%-- ================= Links ================= --%>
a, a:visited { color: var(--cen-negro); }
a:hover { color: #000; }
