// SPDX-License-Identifier: GPL-2.0-only
use super::*;
use anything_share_core::l10n::L;
use anything_share_core::relay::{Relay, RelayEnd, RelayRule};
use serde_json::json;
pub(super) const FLOAT_OPTION: usize = 13;
pub(super) const PLUS_OPTION: usize = 14;
pub(super) const MTA_V1_OPTION: usize = 15;
pub(super) const PLUS_NO_FALLBACK_OPTION: usize = 16;
pub(super) const PLUS_APP_PASSWORD_OPTION: usize = 17;
const KEYS: [&str; PLUS_APP_PASSWORD_OPTION + 1] = [
    "Discoverable",
    "LocalSendOn",
    "QuickShareOn",
    "HuaweiShareOn",
    "XiaomiShareOn",
    "MtaOn",
    "ShowTransferSpeed",
    "CheckUpdates",
    "PreviewUpdates",
    "DeleteInstallerAfterInstall",
    "AppleIdOn",
    "PreserveTimestamps",
    "AutoCopyReceivedText",
    "DragFloatWindow",
    "AppleIdPlusOn",
    "MtaV1On",
    "AppleIdPlusNoHeaderFallback",
    "AppleIdPlusAppPasswordContacts",
];
#[cfg(test)]
const SHARING_MODULES: [&str; 7] = [
    "mta",
    "mtav1",
    "localsend",
    "quickshare",
    "huaweishare",
    "xiaomi",
    "relay",
];

#[cfg(test)]
fn has_sharing_content(available: &[&str], installed: &serde_json::Value) -> bool {
    SHARING_MODULES.iter().any(|m| available.contains(m))
        || installed["plugins"]
            .as_array()
            .is_some_and(|plugins| plugins.iter().any(|p| p["category"] == "protocol"))
}

#[cfg(test)]
fn show_sharing_empty_state(
    demo: bool,
    available: &[&str],
    installed: &serde_json::Value,
) -> bool {
    !demo && !installed.is_null() && !has_sharing_content(available, installed)
}

fn option_required_module(index: usize) -> Option<&'static str> {
    match index {
        1 => Some("localsend"),
        2 => Some("quickshare"),
        3 => Some("huaweishare"),
        4 => Some("xiaomi"),
        5 => Some("mta"),
        MTA_V1_OPTION => Some(anything_share_core::modules::Modules::MTA_V1),
        FLOAT_OPTION => Some("dragfloat"),
        PLUS_OPTION | PLUS_NO_FALLBACK_OPTION | PLUS_APP_PASSWORD_OPTION => {
            Some(anything_share_core::modules::Modules::APPLE_ID_PLUS)
        }
        _ => None,
    }
}

impl Ui {
    pub fn save(&mut self, w: &mut Window, cx: &mut Context<Self>) {
        // Saving commits the recorded draft, so leave the recorder idle even
        // when the save request fails and the settings window stays open.
        self.prefs.general.recording = false;
        let mut patch = json!({});
        self.prefs.general.patch(&self.state,&mut patch);
        if let Some(radius)=self.prefs.general.radius {
            if radius!=self.state.card_radius{patch["CardRadius"]=json!(radius)}
        }
        let name = self.edit.text.trim();
        if !name.is_empty() && name != self.name && name.chars().count() <= 64 {
            patch["DeviceName"] = json!(name);
            patch["DeviceNameFromPc"] = json!(null)
        }
        if self.accent != self.state.accent
            && self.state.themes.iter().any(|t| skin::id(t) == self.accent)
        {
            patch["Accent"] = json!(self.accent);
        }
        if self.hub != self.state.hub {
            patch["HubIcon"] = json!(["auto", "desktop", "laptop"][self.hub]);
        }
        if let Some(edge) = self.float_choice {
            patch["DragFloatDock"] = json!(edge);
            for k in ["DragFloatAnchor", "DragFloatX", "DragFloatY"] {
                patch[k] = json!(-1.0);
            }
        }
        if self.tray != self.state.tray {
            patch["TrayIcon"] = json!(["colour", "mono"][self.tray]);
        }
        if self.contacts != self.state.contacts {
            patch["Receive"] = json!(if self.contacts {
                "contacts"
            } else {
                "everyone"
            });
        }
        if self.sort != self.state.sort {
            patch["SortReceivedFiles"] = json!(self.sort)
        }
        if self.state.finder_installed && self.finder_look != self.state.finder_look {
            patch["FinderLook"] = json!(self.finder_look);
        }
        if self.language != self.state.language {
            patch["Language"] = json!(self.language);
        }
        if self.sort_language != self.state.sort_language {
            patch["SortFolderLanguage"] = json!(self.sort_language);
        }
        if self.folder != self.state.folder && !self.folder.is_empty() {
            patch["SaveFolder"] = json!(self.folder)
        }
        {
            let (source, base) = with_update_source(self, |d| (d.source.clone(), d.base.clone()));
            if source != base {
                patch["UpdateSource"] = json!(source);
            }
        }
        for (i, (old, new)) in self.state.options.iter().zip(&self.options).enumerate() {
            let required = option_required_module(i);
            if old != new && required.is_none_or(|m| self.state.available.contains(&m)) {
                patch[KEYS[i]] = json!(new)
            }
        }
        if self.prefs.busy {
            return;
        }
        let current_xiaomi_mode = if self.state.xiaomi_mode == "everyone" {
            "everyone"
        } else {
            "account"
        };
        let xiaomi_mode = self.prefs.xiaomi_mode.unwrap_or(current_xiaomi_mode);
        if xiaomi_mode != current_xiaomi_mode {
            patch["XiaomiMode"] = json!(xiaomi_mode);
        }
        if let Some([info, agent]) = &self.prefs.headers {
            let info = info.read(cx).text.trim();
            let agent = agent.read(cx).text.trim();
            if info.chars().count() > 256 || agent.chars().count() > 256 {
                self.prefs.message = L::t("aid.headerTooLong");
                return;
            }
            if info != self.state.client_info {
                patch["AppleIdClientInfo"] = json!(info)
            }
            if agent != self.state.user_agent {
                patch["AppleIdUserAgent"] = json!(agent)
            }
        }
        if !self.options.get(10).copied().unwrap_or(false) && self.state.contacts {
            patch["Receive"] = json!("everyone");
        }
        let mut commands=match self.prefs.hardware.commands(&self.state.wifi){
            Ok(v)=>v,
            Err(e)=>{self.prefs.message=e;return}
        };
        self.prefs.network.collect(&self.state,&mut patch,&mut commands);
        {
            let relay = with_relay(self, |d| d.clone());
            if relay.rules != relay.base {
                patch["RelayRules"] = json!(Relay::save(&relay.rules));
            }
            if relay.keep != relay.keep_base {
                patch["MtaRelayKeepLocal"] = json!(relay.keep);
            }
            if let Some(on) = relay.on {
                if on != self.state.relay_on && self.state.available.contains(&"relay") {
                    patch["RelayOn"] = json!(on);
                }
            }
        }
        if (patch == json!({}) && commands.is_empty()) || self.demo {
            if self.demo{self.preview_saved_geometry(cx)}
            self.finish_editor(w,cx);
            return;
        }
        let Some(l) = self.live.clone() else { return };
        let language = (self.language != self.state.language).then(|| self.language.clone());
        self.prefs.busy = true;
        cx.spawn_in(w, async move |weak, cx| {
            let result = async{
                if !commands.is_empty(){l.request("hardware_options",json!(commands)).await?;}
                if patch!=json!({}){l.request("save", patch).await?;}
                Ok::<_,String>(())
            }.await;
            let _ = weak.update_in(cx, |ui, w, cx| {
                ui.prefs.busy = false;
                match result {
                    Ok(_) => {
                        if let Some(code) = language.as_deref() {
                            L::use_lang(code);
                            cx.refresh_windows();
                        }
                        with_update_source(ui, |d| {
                            d.base = d.source.clone();
                            d.open = false;
                        });
                        ui.finish_editor(w,cx)
                    }
                    Err(e) => {
                        ui.prefs.message = e;
                        cx.notify()
                    }
                }
            });
        })
        .detach();
    }
    pub(super) fn switch(&self, index: usize, y: f32, cx: &mut Context<Self>) -> Stateful<Div> {
        let on = self.options.get(index).copied().unwrap_or(false);
        accessibility::toggle(click(
            pages::toggle(482., y, on, self.still),
            800 + index,
            cx,
            move |s, w, cx| {
                if matches!(
                    index,
                    PLUS_OPTION | PLUS_NO_FALLBACK_OPTION | PLUS_APP_PASSWORD_OPTION
                ) {
                    s.apply_immediate_option(index, w, cx);
                } else if let Some(v) = s.options.get_mut(index) {
                    *v = !*v
                }
            },
        ), L::t(["set.discoverable","ls.on","qs.on","hw.on","mx.on","mta.on",
            "set.showSpeed","set.checkUpdates","set.previewUpdates","set.deleteInstaller",
            "aid.on","set.preserveTimestamps","set.autoCopyText","set.dragFloat",
            "store.item.appleidplus","mtav1.on","aid.plusNoFallback","aid.plusContactAuth"][index]), on)
    }

    // Plus selects the helper and its options for the next sign-in or refresh.
    // Apply them immediately so the account dialog cannot use a stale draft.
    fn apply_immediate_option(&mut self, index: usize, w: &mut Window, cx: &mut Context<Self>) {
        if self.prefs.busy {
            return;
        }
        let Some(old) = self.options.get(index).copied() else {
            return;
        };
        if self.demo {
            self.options[index] = !old;
            cx.notify();
            return;
        }
        let Some(live) = self.live.clone() else {
            return;
        };
        let key = KEYS[index];
        self.options[index] = !old;
        self.prefs.busy = true;
        cx.notify();
        cx.spawn_in(w, async move |weak, cx| {
            let result = live.request("save", json!({key: !old})).await;
            let _ = weak.update_in(cx, |ui, _, cx| {
                ui.prefs.busy = false;
                match result {
                    Ok(_) => {
                        if let Some(v) = ui.state.options.get_mut(index) {
                            *v = !old;
                        }
                        ui.read_existing(cx);
                    }
                    Err(error) => {
                        ui.options[index] = old;
                        ui.prefs.message = error;
                    }
                }
                cx.notify();
            });
        })
        .detach();
    }
    pub fn section(&self, win: &Window, cx: &mut Context<Self>) -> Div {
        let mut list = div().relative().w_full().h(px(584.));
        match self.tab {
            1 => return self.network_page(cx),
            2 => return self.apple_section(cx),
            3 => {
                // Anything Share: direct ON/OFF toggles for LocalSend and Google Quick Share.
                // AirDrop is always built-in; OPPO, Xiaomi, Huawei, Relay, and third-party plugins are removed.
                let mut top = 16.;
                for (key, title_key, desc_key) in [
                    (1, "ls.on", "ls.onHint"),
                    (2, "qs.on", "qs.hint"),
                ] {
                    let title = L::t(title_key);
                    let desc = thai::wrap(cx, L::t(desc_key), 432., 12.);
                    let detail = forms::height(cx, &desc, 432.);
                    let mut protocol = forms::Group::new();
                    protocol.append(
                        48. + detail,
                        div()
                            .child(
                                at(32., 12., 432., 20.)
                                    .flex()
                                    .items_center()
                                    .gap(px(8.))
                                    .child(strong(label(title, 13., INK)).min_w_0().truncate()),
                            )
                            .child(forms::note(32., 36., 432., detail, desc))
                            .child(self.switch(key, 12., cx)),
                    );
                    list = protocol.place(list, &mut top);
                }
                list = list.h(px(top + 10.));
            }
            4 => return self.modules(cx),
            5 => return self.store(cx),
            6 => return self.hardware_page(cx),
            8 => return self.mcp_page(cx),
            i if i >= apps::FIRST => return self.app_page(cx),
            7 => {
                let mut top = 16.;
                list = self.about_header(list, &mut top, win, cx);
                let mut checks = self.update_heading(cx);
                if !self.prefs.updates_expanded {
                    list = checks.place(list, &mut top);
                    return self.about_support(list, &mut top, cx);
                }
                for (i,key,hint) in [(8,"set.previewUpdates",String::new())]{
                    let cy=checks.row(cx,L::t(key),hint,40.,false);
                    checks.child(self.switch(i,cy-10.,cx));
                }
                let source_y = top + checks.row(cx, L::t("set.updateSource"), L::t("set.updateSourceHint"), 160., false) - 16.;
                let cy = checks.row(cx, L::t("set.deleteInstaller"), L::t("set.deleteInstallerHint"), 40., false);
                checks.child(self.switch(9, cy - 10., cx));
                list = checks.place(list, &mut top);
                list = self.about_support(list, &mut top, cx);
                // 更新下载源（同 WPF UpdateSourceBox）：auto / github / mirrors。
                // Snapshot has no update_source field, so the draft reads the
                // saved value from settings.json (same as RelayDraft::load).
                let draft = with_update_source(self, |d| d.clone());
                let choices = update_source_choices();
                let selected = choices
                    .iter()
                    .position(|(v, _)| *v == draft.source)
                    .unwrap_or(0);
                let open = draft.open;
                list = list
                    .child(click(
                        panel(
                            360.,source_y,160.,32.,6.,if open{TINT}else{skin::DIALOG},
                        )
                        .child(txt(12.,16.,120.,choices[selected].1.clone(),12.,INK))
                        .child(icon(144.,16.,"\u{e70d}",9.,SUB)),
                        931_000,
                        cx,
                        move |s, _, _| {
                            with_update_source(s, |d| d.open = !d.open);
                        },
                    ));
                if open {
                    let n = choices.len();
                    let mh = 8. + n as f32 * 28.;
                    let mut menu = panel(360.,source_y-4.-mh,160.,mh,6.,CARD)
                        .restyle(Part::Popup).shadow(motion::popup_shadow(1.))
                        .occlude()
                        .id(("update-source-picker", 0usize));
                    for (i, (value, name)) in choices.into_iter().enumerate() {
                        let sel = i == selected;
                        let mut row = at(4., 4. + i as f32 * 28., 152., 28.).shape(Part::Chip, 5.);
                        if sel {
                            row = row.bg(rgb(TINT));
                        } else {
                            row = row.hover(|s| s.bg(rgb(TINT)));
                        }
                        let entry = press(row, 931_100 + i, cx, move |s, _, _| {
                            let value = value.clone();
                            with_update_source(s, |d| {
                                d.source = value;
                                d.open = false;
                            });
                        });
                        let text = txt(8., 14., 136., name, 12., if sel { TEAL } else { INK });
                        let text = if sel { strong(text) } else { text };
                        menu = menu.child(entry.child(text));
                    }
                    list = list
                        .child(at(0.,0.,forms::WIDTH,top+12.).occlude().on_mouse_down(
                            MouseButton::Left,
                            cx.listener(|s, _, _, cx| {
                                with_update_source(s, |d| d.open = false);
                                cx.notify()
                            }),
                        ))
                        .child(menu);
                }
            }
            _ => {}
        }
        list
    }
}

/// 中继编辑器草稿。`Ui` 不能加字段，状态就跟着这里走；
/// 每个设置窗口一个 `owner`，换窗口时从磁盘重新读。
#[derive(Clone, Default)]
struct RelayDraft {
    owner: u64,
    rules: Vec<RelayRule>,
    base: Vec<RelayRule>,
    keep: bool,
    keep_base: bool,
    on: Option<bool>,
}

impl RelayDraft {
    fn load(ui: &Ui, owner: u64) -> Self {
        let mut d = Self {
            owner,
            ..Self::default()
        };
        if ui.demo {
            let air = |n: &str| RelayEnd::new(RelayEnd::AIRDROP, n, n);
            d.rules = vec![
                RelayRule {
                    from: air("iPhone"),
                    to: air("MacBook Air"),
                },
                RelayRule {
                    from: air("iPhone 15 Pro Max"),
                    to: air("iPad Pro"),
                },
            ];
            d.on = Some(true);
            d.keep = true;
        } else if let Ok(paths) = AppPaths::discover() {
            if let Ok(s) = SettingsRepository(paths.settings).load() {
                d.rules = Relay::load(&s.relay_rules);
                d.keep = s.mta_relay_keep_local;
                d.on = Some(s.relay_on);
            }
        }
        d.base = d.rules.clone();
        d.keep_base = d.keep;
        d
    }
}

/// 更新下载源草稿（同 `RelayDraft`，按设置窗口 owner 存，避免改动 main.rs 的 `Ui`）。
#[derive(Clone, Default)]
pub(super) struct UpdateSourceDraft {
    pub(super) owner: u64,
    pub(super) source: String,
    pub(super) base: String,
    pub(super) open: bool,
}

static UPDATE_SOURCE: std::sync::Mutex<Option<UpdateSourceDraft>> = std::sync::Mutex::new(None);

/// 与 WPF `UpdateSourceBox` / `Updater.Mirrors` 相同的有限选项集合：
/// `auto`、`github`，再加上每个镜像源 URL。
fn update_source_choices() -> Vec<(String, String)> {
    let mut out = vec![
        ("auto".to_string(), L::t("set.updateSource.auto")),
        ("github".to_string(), L::t("set.updateSource.github")),
    ];
    for (i, mirror) in anything_share_core::updater::MIRRORS.iter().enumerate() {
        let n = i + 1;
        out.push(((*mirror).to_string(), L::f("set.updateSource.mirror", &[&n])));
    }
    out
}

/// 读取当前设置窗口的草稿；新窗口首次访问时从 settings.json 取 `update_source`。
pub(super) fn with_update_source<T>(ui: &Ui, f: impl FnOnce(&mut UpdateSourceDraft) -> T) -> T {
    let mark = relay_mark(ui);
    let mut slot = UPDATE_SOURCE.lock().unwrap_or_else(|e| e.into_inner());
    let stale = match slot.as_ref() {
        Some(d) => mark != 0 && d.owner != mark,
        None => true,
    };
    if stale {
        let mut source = "auto".to_string();
        if !ui.demo {
            if let Ok(paths) = AppPaths::discover() {
                if let Ok(s) = SettingsRepository(paths.settings).load() {
                    source = s.update_source;
                }
            }
        }
        *slot = Some(UpdateSourceDraft {
            owner: mark,
            base: source.clone(),
            source,
            open: false,
        });
    }
    f(slot.get_or_insert_with(UpdateSourceDraft::default))
}

static RELAY: std::sync::Mutex<Option<RelayDraft>> = std::sync::Mutex::new(None);

/// Drop per-window drafts (relay rules, update source) when a fresh settings
/// window is created, so cancelled edits do not leak into the next session.
pub(super) fn reset_drafts() {
    *UPDATE_SOURCE.lock().unwrap_or_else(|e| e.into_inner()) = None;
    *RELAY.lock().unwrap_or_else(|e| e.into_inner()) = None;
}

fn relay_mark(ui: &Ui) -> u64 {
    ui.prefs
        .headers
        .as_ref()
        .map_or(0, |h| h[0].entity_id().as_u64())
}

fn with_relay<T>(ui: &Ui, f: impl FnOnce(&mut RelayDraft) -> T) -> T {
    let mark = relay_mark(ui);
    let mut slot = RELAY.lock().unwrap_or_else(|e| e.into_inner());
    let stale = match slot.as_ref() {
        Some(d) => mark != 0 && d.owner != mark,
        None => true,
    };
    if stale {
        *slot = Some(RelayDraft::load(ui, mark));
    }
    let draft = slot.get_or_insert_with(RelayDraft::default);
    f(draft)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[::core::prelude::v1::test]
    fn sharing_content_requires_protocol_or_relay_module_or_plugin() {
        assert!(!has_sharing_content(&["radar"], &json!({})));
        assert!(!has_sharing_content(
            &["radar"],
            &json!({"plugins": [{"id": "x", "category": "tool"}]}),
        ));
        assert!(has_sharing_content(&["radar", "mtav1"], &json!({})));
        assert!(has_sharing_content(&["radar", "relay"], &json!({})));
        assert!(has_sharing_content(
            &["radar"],
            &json!({"plugins": [{"id": "x", "category": "protocol"}]}),
        ));
    }

    #[::core::prelude::v1::test]
    fn empty_state_waits_for_installed_plugins_to_load() {
        assert!(!show_sharing_empty_state(
            false,
            &["radar"],
            &serde_json::Value::Null,
        ));
        assert!(show_sharing_empty_state(
            false,
            &["radar"],
            &json!({"plugins": []}),
        ));
        assert!(!show_sharing_empty_state(
            true,
            &["radar"],
            &json!({"plugins": []}),
        ));
        assert!(!show_sharing_empty_state(
            false,
            &["radar"],
            &json!({"plugins": [{"id": "x", "category": "protocol"}]}),
        ));
    }

    #[::core::prelude::v1::test]
    fn option_save_gate_covers_mtav1() {
        assert_eq!(option_required_module(5), Some("mta"));
        assert_eq!(option_required_module(MTA_V1_OPTION), Some("mtav1"));
    }
}
