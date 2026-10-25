extends SceneTree

## Focused layout and authority contract for the reusable visual presenter.

const PRESENTER_SCENE := preload("res://scenes/ui/caption_presenter.tscn")
const VIEWPORTS := [
	Vector2i(1280, 720),
	Vector2i(1920, 1080),
	Vector2i(1920, 1200),
	Vector2i(3440, 1440),
]
const UI_SCALES := [0.75, 0.8, 1.0, 1.5, 1.6]

var _assertions := 0
var _failures: Array[String] = []


func _initialize() -> void:
	if "--caption-combined-hud" in OS.get_cmdline_user_args():
		_run_combined_hud_case()
		return
	_run()


func _run() -> void:
	var viewport := SubViewport.new()
	viewport.name = "CaptionLayoutViewport"
	viewport.size = Vector2i(1280, 720)
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(viewport)
	await _test_pre_tree_configuration(viewport)
	var presenter := PRESENTER_SCENE.instantiate() as CaptionPresenter
	viewport.add_child(presenter)
	await process_frame
	await _test_contract_and_snapshot_boundary(presenter)
	await _test_simultaneous_cue_readability(presenter)
	await _test_supported_layout_sweep(viewport, presenter)
	await _test_narrow_source_readability(viewport, presenter)
	await _test_header_resize_lifecycle(viewport, presenter)
	await _test_reentry_requires_current_caption(viewport)
	await _test_detached_layout_currentness(viewport, presenter)
	await _test_queued_layout_currentness(viewport)
	await _test_hidden_and_reduced_flash(presenter)
	_test_authority_audit(presenter)
	presenter.queue_free()
	viewport.queue_free()
	await process_frame
	_finish()


## Opt-in single production-HUD cell. The normal reusable-presenter suite and
## registered rendered capture keep their existing scope and entry points.
func _run_combined_hud_case() -> void:
	var viewport := SubViewport.new()
	viewport.name = "CaptionCombinedHUDViewport"
	viewport.size = Vector2i(1280, 720)
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(viewport)
	var hud_scene := load("res://scenes/ui/hud.tscn") as PackedScene
	var hud := hud_scene.instantiate() as GameHUD
	viewport.add_child(hud)
	await _settle()
	# Match the established HUD layout fixture without _begin's cursor capture.
	hud.set("_started", true)
	(hud.get("_intro") as Control).visible = false
	(hud.get("_hud") as Control).visible = true
	hud.set_mode("piloting")
	hud.set_captions_enabled(true)
	hud.set_ui_scale(1.6)
	var effective := hud.layout_for_viewport(Vector2(1280.0, 720.0))
	var speaker := "S".repeat(CaptionPresentationEvent.MAX_SPEAKER_LENGTH)
	var body := _maximum_text()
	var event := CaptionPresentationEvent.new(
		&"radio.combined-hud-layout", CaptionPresentationEvent.Category.RADIO,
		speaker, body, 12.0, 70)
	var service := CaptionPresentationService.new()
	var admission := service.enqueue(event)
	var snapshot := service.get_presentation_snapshot()
	var applied := hud.apply_caption_presentation_snapshot(snapshot)
	await _settle()
	var presenter := hud.get("_caption_presenter") as CaptionPresenter
	var before := hud.get_caption_presentation_report()
	var token_before := int(presenter.get("_layout_token"))
	await _settle()
	var report := hud.get_caption_presentation_report()
	var panel_node := presenter.get_node("%PanelShell") as PanelContainer
	var margin := presenter.get_node("%PanelMargin") as MarginContainer
	var stack := presenter.get_node("%CaptionStack") as VBoxContainer
	var header := presenter.get_node("%Header") as BoxContainer
	var source := presenter.get_node("%SpeakerLabel") as Label
	var category := presenter.get_node("%CategoryLabel") as Label
	var text := presenter.get_node("%TextLabel") as RichTextLabel
	var panel := report.panel_rect as Rect2
	var safe := report.safe_rect as Rect2
	var source_rect := report.speaker_rect as Rect2
	var category_rect := report.category_rect as Rect2
	var body_rect := report.text_rect as Rect2
	var fonts := Vector3i(category.get_theme_font_size("font_size"),
		source.get_theme_font_size("font_size"), text.get_theme_font_size("normal_font_size"))
	var margins := Vector4i(margin.get_theme_constant("margin_left"),
		margin.get_theme_constant("margin_top"), margin.get_theme_constant("margin_right"),
		margin.get_theme_constant("margin_bottom"))
	var overlays := {}
	for field: String in ["_runtime_status_panel", "_bomber_status_panel",
			"_semantic_transcript_panel", "_toast_panel"]:
		var control := hud.get(field) as Control
		overlays[field] = is_instance_valid(control) and control.is_visible_in_tree()
	var surrounding_rects := {}
	for field: String in ["_brand_block", "_objective_panel", "_minimap", "_help_panel",
			"_interaction_panel", "_telemetry_panel", "_enemy_panel", "_reticle",
			"_reticle_state_label", "_semantic_transcript_toggle"]:
		var control := hud.get(field) as Control
		if is_instance_valid(control) and control.is_visible_in_tree():
			surrounding_rects[field] = control.get_global_rect()
	var converged := token_before == int(presenter.get("_layout_token")) and before == report
	# Emit the complete detached observation before checking any predicate: a
	# failure must retain the actual content, intrinsic demand and safe budget.
	print("CAPTION_COMBINED_HUD_MEASUREMENT: ", var_to_str({
		"viewport_size": viewport.size, "requested_scale": hud.get_ui_scale(),
		"effective_scale": effective, "stored_effective_scale": hud.get("_layout_effective_ui_scale"),
		"host_rect": presenter.get_global_rect(), "event_valid": event.is_valid(),
		"admission": admission, "snapshot_applied": applied, "snapshot": snapshot,
		"applied_snapshot": hud.get_caption_presentation_snapshot(), "layout": report,
		"category_string_length": category.text.length(), "speaker_payload_length": speaker.length(),
		"speaker_label_length": source.text.length(), "body_length": text.text.length(),
		"font_pixel_sizes_category_source_body": fonts, "margins_left_top_right_bottom": margins,
		"stack_separation": stack.get_theme_constant("separation"),
		"header_rect": header.get_global_rect(), "header_vertical": header.vertical,
		"header_separation": header.get_theme_constant("separation"),
		"source_lines": source.get_line_count(), "source_visible_lines": source.get_visible_line_count(),
		"intrinsic_panel_minimum": panel_node.get_combined_minimum_size(),
		"maximum_safe_height": report.panel_maximum_height, "token_before": token_before,
		"token_after": presenter.get("_layout_token"), "converged": converged,
		"foreground_visible": overlays, "surrounding_visible_rects_diagnostic_only": surrounding_rects,
	}.duplicate(true)))
	var expected_effective := minf(1.6, minf(1280.0 / 1180.0, 720.0 / 690.0))
	var narrow := panel.size.x < CaptionPresenter.BASE_MIN_PANEL_WIDTH * effective
	var expected_inset := roundi((8.0 if narrow else 20.0) * effective)
	var predicates := [
		[event.is_valid() and bool(admission.accepted) and applied
			and speaker.length() == 64 and body.length() == 512
			and snapshot == hud.get_caption_presentation_snapshot()
			and source.text == "SOURCE · %s" % speaker and text.text == body
			and category.text == "[RADIO]  MED · 12s",
			"the real service accepts and the actual HUD preserves the exact combined payload"],
		[hud.are_captions_enabled() and presenter.is_visible_in_tree()
			and hud.get("_state_mode") == GameHUD.MODE_PILOTING
			and not overlays.values().has(true), "the selected ordinary piloting composition is visible without foreground overlays"],
		[is_equal_approx(hud.get_ui_scale(), 1.6) and is_equal_approx(effective, expected_effective)
			and is_equal_approx(float(report.ui_scale), effective)
			and is_equal_approx(float(hud.get("_layout_effective_ui_scale")), effective),
			"the requested scale resolves through the actual gameplay HUD ceiling"],
		[fonts == Vector3i(roundi(15.0 * effective), roundi(18.0 * effective), roundi(22.0 * effective))
			and margins == Vector4i(roundi(28.0 * effective), expected_inset, roundi(28.0 * effective), expected_inset)
			and stack.get_theme_constant("separation") == roundi(8.0 * effective)
			and is_equal_approx(float(report.effective_safe_margin_bottom), 272.0 * effective),
			"the original scaled fonts, framing and normal HUD bottom reservation remain intact"],
		[converged, "the actual layout token and detached geometry converge"],
		[safe.grow(0.51).encloses(panel) and panel.grow(0.51).encloses(source_rect)
			and panel.grow(0.51).encloses(category_rect) and panel.grow(0.51).encloses(body_rect)
			and safe.grow(0.51).encloses(source_rect) and safe.grow(0.51).encloses(category_rect)
			and safe.grow(0.51).encloses(body_rect), "all caption channels remain inside the existing panel and safe rectangle"],
		[not source_rect.intersects(category_rect) and not source_rect.intersects(body_rect)
			and not category_rect.intersects(body_rect), "the category, source and body channels do not overlap"],
		[source.get_visible_line_count() == source.get_line_count() and not source.clip_text
			and source.text_overrun_behavior == TextServer.OVERRUN_NO_TRIMMING
			and not bool(report.text_clipped) and text.fit_content and not text.scroll_active,
			"the complete source and body remain visible without clipping or truncation"],
	]
	for predicate: Array in predicates:
		_check(bool(predicate[0]), str(predicate[1]))
		if not bool(predicate[0]):
			break
	viewport.queue_free()
	await process_frame
	if _failures.is_empty():
		print("CAPTION_COMBINED_HUD_TEST_OK: %d assertions" % _assertions)
		quit(0)
	else:
		printerr("CAPTION_COMBINED_HUD_TEST_FAILED: %s" % "; ".join(_failures))
		quit(1)


func _test_pre_tree_configuration(viewport: SubViewport) -> void:
	var preconfigured := PRESENTER_SCENE.instantiate() as CaptionPresenter
	_check(
		preconfigured != null
		and preconfigured.set_ui_scale(1.5)
		and preconfigured.set_host_bottom_safe_margin(216.0)
		and not preconfigured.apply_presentation_snapshot(_snapshot(false, "Pre-tree snapshot.")),
		"pre-tree layout configuration remains accepted while live snapshot presentation rejects"
	)
	if preconfigured == null:
		return
	viewport.add_child(preconfigured)
	await _settle()
	var report := preconfigured.get_layout_report()
	_check(
		is_equal_approx(preconfigured.get_ui_scale(), 1.5)
		and is_equal_approx(float(report.effective_safe_margin_bottom), 216.0),
		"pre-tree layout configuration commits on first live entry"
	)
	preconfigured.queue_free()
	await process_frame


func _test_contract_and_snapshot_boundary(presenter: CaptionPresenter) -> void:
	var contract := presenter.get_layout_contract()
	_check(
		float(contract.minimum_ui_scale) == 0.75
		and float(contract.maximum_ui_scale) == 1.6
		and float(contract.base_minimum_panel_width) == 560.0
		and float(contract.base_maximum_panel_width) == 960.0
		and float(contract.base_minimum_panel_height) == 104.0
		and float(contract.base_safe_margin_x) == 32.0
		and float(contract.base_safe_margin_top) == 24.0
		and float(contract.base_safe_margin_bottom) == 42.0
		and contract.host_bottom_safe_margin_unit == &"physical_viewport_pixels"
		and contract.maximum_panel_height_policy == &"viewport_minus_scaled_safe_top_and_bottom"
		and int(contract.maximum_text_characters) == 512
		and contract.priority_marker_policy == &"high_80_medium_60_other_low"
		and contract.expiry_marker_policy == &"ceil_service_remaining_seconds_clamped_1_to_30",
		"layout contract freezes exact UI-scale, panel, safe-area and text bounds"
	)
	var accessibility := presenter.get_accessibility_contract()
	_check(
		bool(accessibility.captions_are_textual)
		and bool(accessibility.category_is_textual)
		and bool(accessibility.speaker_is_textual)
		and bool(accessibility.source_marker_is_textual)
		and bool(accessibility.priority_and_expiry_are_textual)
		and float(accessibility.body_contrast_ratio_minimum) >= 7.0
		and float(accessibility.speaker_contrast_ratio_minimum) >= 7.0
		and float(accessibility.category_contrast_ratio_minimum) >= 7.0
		and float(accessibility.border_contrast_ratio_minimum) >= 7.0
		and accessibility.reduced_flash_policy == &"steady_no_flash"
		and accessibility.standard_transition_policy == &"consumer_standard"
		and int(accessibility.animation_player_count) == 0
		and int(accessibility.owned_tween_count) == 0
		and bool(accessibility.input_transparent)
		and accessibility.captions_enabled_authority == &"caller_accessibility_settings"
		and accessibility.expiry_time_source == &"service_snapshot_remaining_physics_seconds"
		and not bool(accessibility.audio_authority)
		and not bool(accessibility.gameplay_authority),
		"accessibility contract freezes semantic text, contrast, reduced-flash and authority boundaries"
	)
	_check(
		not presenter.set_ui_scale(0.74)
		and not presenter.set_ui_scale(1.61)
		and not presenter.set_ui_scale(NAN)
		and is_equal_approx(presenter.get_ui_scale(), 1.0),
		"UI scale outside 0.75..1.6 rejects without changing committed scale"
	)
	_check(
		presenter.set_host_bottom_safe_margin(272.0)
		and not presenter.set_host_bottom_safe_margin(-1.0)
		and not presenter.set_host_bottom_safe_margin(NAN),
		"a host can reserve a validated physical bottom band without weakening other safe margins"
	)
	presenter.clear_host_bottom_safe_margin()
	var source := _snapshot(false, "Detached snapshot text.")
	_check(presenter.apply_presentation_snapshot(source), "valid service presentation snapshot is accepted")
	(source.caption as Dictionary)["text"] = "caller mutation"
	var detached := presenter.get_applied_snapshot()
	(detached.caption as Dictionary)["speaker"] = "snapshot mutation"
	await _settle()
	var report := presenter.get_layout_report()
	_check(
		str(report.rendered_text) == "Detached snapshot text."
		and str(report.rendered_speaker) == "SOURCE · Mudds Controller"
		and str(presenter.get_applied_snapshot().caption.speaker) == "Mudds Controller",
		"input and returned presentation snapshots are deeply detached from rendered state"
	)
	var before := presenter.get_applied_snapshot()
	var malformed := _snapshot(false, "Malformed")
	malformed["service_id"] = &"lookalike"
	_check(not presenter.apply_presentation_snapshot(malformed) and presenter.get_applied_snapshot() == before, "non-service snapshot lookalikes reject without visual mutation")
	var mismatched_category := _snapshot(false, "Malformed")
	(mismatched_category.caption as Dictionary)["category_id"] = &"system"
	_check(not presenter.apply_presentation_snapshot(mismatched_category), "category integer and colour-independent label ID must agree")
	var wrong_scalar_types := _snapshot(false, "Malformed")
	wrong_scalar_types["generation"] = "3"
	(wrong_scalar_types.caption as Dictionary).erase("sequence")
	_check(
		not presenter.apply_presentation_snapshot(wrong_scalar_types),
		"service generation and caption sequence retain their exact scalar types"
	)


func _test_simultaneous_cue_readability(presenter: CaptionPresenter) -> void:
	var cases := [
		[&"system", "Threat warning", &"combat.alert", 90, 3.01, "[SYSTEM]  HIGH · 4s"],
		[&"radio", "Activity board", &"activity.checkpoint", 65, 2.0, "[RADIO]  MED · 2s"],
		[&"ambient", "Damage control", &"repair.complete", 45, 0.1, "[AMBIENT]  LOW · 1s"],
	]
	for cue: Array in cases:
		var snapshot := _semantic_snapshot(
			StringName(cue[0]),
			str(cue[1]),
			StringName(cue[2]),
			int(cue[3]),
			float(cue[4])
		)
		_check(presenter.apply_presentation_snapshot(snapshot), "%s caption snapshot is accepted" % str(cue[2]))
		await _settle()
		var report := presenter.get_layout_report()
		_check(
			str(report.rendered_category) == str(cue[5])
			and not str(report.rendered_category).contains("P%d" % int(cue[3]))
			and str(report.rendered_speaker) == "SOURCE · %s" % str(cue[1])
			and str(report.rendered_text) == "Concurrent semantic cue.",
			"%s remains identifiable by textual source/category, priority and bounded expiry" % str(cue[2])
		)


func _test_supported_layout_sweep(viewport: SubViewport, presenter: CaptionPresenter) -> void:
	var failures := PackedStringArray()
	var cases := 0
	var long_text := _maximum_text()
	for viewport_size: Vector2i in VIEWPORTS:
		viewport.size = viewport_size
		for scale: float in UI_SCALES:
			presenter.set_ui_scale(scale)
			presenter.apply_presentation_snapshot(_snapshot(false, long_text))
			await _settle()
			var report := presenter.get_layout_report()
			var panel := report.panel_rect as Rect2
			var safe := report.safe_rect as Rect2
			var available_width := float(viewport_size.x) - 2.0 * CaptionPresenter.BASE_SAFE_MARGIN_X * scale
			var expected_width := minf(CaptionPresenter.BASE_MAX_PANEL_WIDTH * scale, available_width)
			var inside_safe := (
				panel.position.x >= safe.position.x - 0.51
				and panel.end.x <= safe.end.x + 0.51
				and panel.position.y >= safe.position.y - 0.51
				and panel.end.y <= safe.end.y + 0.51
			)
			var dimensions_valid := (
				is_equal_approx(panel.size.x, expected_width)
				and panel.size.y >= CaptionPresenter.BASE_MIN_PANEL_HEIGHT * scale - 0.51
				and panel.size.y <= float(report.panel_maximum_height) + 0.51
			)
			var typography_valid := (
				str(report.rendered_category) == "[RADIO]  MED · 9s"
				and str(report.rendered_speaker) == "SOURCE · Mudds Controller"
				and str(report.rendered_text).length() == 512
				and int(report.text_line_count) > 1
				and not bool(report.text_clipped)
			)
			if not inside_safe or not dimensions_valid or not typography_valid:
				failures.append(
					"%dx%d @ %.1f panel=%s safe=%s content=%.1f text=%s"
					% [
						viewport_size.x,
						viewport_size.y,
						scale,
						str(panel),
						str(safe),
						float(report.text_content_height),
						str(report.text_rect),
					]
				)
			print(
				"MEASURED caption layout %dx%d @ %.2f panel=%s lines=%d content=%.1f"
				% [
					viewport_size.x,
					viewport_size.y,
					scale,
					str(panel),
					int(report.text_line_count),
					float(report.text_content_height),
				]
			)
			cases += 1
	_check(
		failures.is_empty(),
		"512-character text wraps without clipping inside safe bounds across %d 1280x720/16:9/16:10/ultrawide scale cases%s"
		% [cases, "" if failures.is_empty() else " -- " + "; ".join(failures)]
	)
	_check(
		_contrast_ratio(CaptionPresenter.TEXT_INK, CaptionPresenter.PANEL_BACKGROUND) >= 7.0
		and _contrast_ratio(CaptionPresenter.SPEAKER_INK, CaptionPresenter.PANEL_BACKGROUND) >= 7.0
		and _contrast_ratio(CaptionPresenter.CATEGORY_INK, CaptionPresenter.PANEL_BACKGROUND) >= 7.0
		and _contrast_ratio(CaptionPresenter.PANEL_BORDER, CaptionPresenter.PANEL_BACKGROUND) >= 7.0,
		"body, speaker, category and border each retain high contrast against the panel"
	)


func _test_narrow_source_readability(viewport: SubViewport, presenter: CaptionPresenter) -> void:
	# A composed HUD owns the outer columns. Exercise proportional bands and
	# a constrained physical band at maximum scale on the smaller viewport.
	presenter.set_anchors_preset(Control.PRESET_TOP_LEFT)
	var speaker := "Fabrication Annex Traffic Controller — West Approach Dispatch"
	var cases := [
		[Vector2i(1920, 1080), 500.0, 1.0],
		[Vector2i(1920, 1080), 800.0, 1.6],
		[Vector2i(1280, 720), 500.0, 1.6],
	]
	for layout_case: Array in cases:
		viewport.size = layout_case[0] as Vector2i
		var band_width := float(layout_case[1])
		var scale := float(layout_case[2])
		presenter.position = Vector2(390.0, 0.0)
		presenter.size = Vector2(band_width, float(viewport.size.y))
		presenter.set_ui_scale(scale)
		var snapshot := _snapshot(false, "Hold for crossing traffic.")
		(snapshot.caption as Dictionary)["speaker"] = speaker
		_check(presenter.apply_presentation_snapshot(snapshot), "long source snapshot is accepted in a narrow composed HUD band")
		await _settle()
		var source := presenter.get_node("%SpeakerLabel") as Label
		var report := presenter.get_layout_report()
		var source_rect := source.get_global_rect()
		var panel := report.panel_rect as Rect2
		_check(
			source.get_line_count() > 1
			and source.get_visible_line_count() == source.get_line_count()
			and not source.clip_text
			and source.text_overrun_behavior == TextServer.OVERRUN_NO_TRIMMING
			and source.text == "SOURCE · %s" % speaker
			and source_rect.position.x >= panel.position.x
			and source_rect.end.x <= panel.end.x
			and source_rect.position.y >= panel.position.y
			and source_rect.end.y <= (report.text_rect as Rect2).position.y
			and not bool(report.text_clipped),
			"full distinguishing source wraps visibly in %.0fpx band at %.1f scale without ellipsis or body clipping" % [band_width, scale]
		)
	presenter.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	presenter.set_ui_scale(1.0)
	await _settle()


func _test_header_resize_lifecycle(viewport: SubViewport, presenter: CaptionPresenter) -> void:
	viewport.size = Vector2i(1180, 690)
	presenter.set_anchors_preset(Control.PRESET_TOP_LEFT)
	presenter.position = Vector2(378.0, 0.0)
	presenter.set_ui_scale(1.0)
	presenter.set_host_bottom_safe_margin(126.0)
	var snapshot := _snapshot(false, "[ hostile craft destroyed ]")
	(snapshot.caption as Dictionary)["speaker"] = "S".repeat(CaptionPresentationEvent.MAX_SPEAKER_LENGTH)
	presenter.apply_presentation_snapshot(snapshot)
	var header := presenter.get_node("%Header") as BoxContainer
	for band_width: float in [462.0, 1024.0, 462.0]:
		presenter.size = Vector2(band_width, 690.0)
		await _settle()
		var report := presenter.get_layout_report()
		var panel := report.panel_rect as Rect2
		var category := report.category_rect as Rect2
		var source := report.speaker_rect as Rect2
		var narrow := band_width == 462.0
		var settled_token := int(presenter.get("_layout_token"))
		await _settle()
		var panel_node := presenter.get_node("%PanelShell") as PanelContainer
		var intrinsic_height := clampf(panel_node.get_combined_minimum_size().y,
			CaptionPresenter.BASE_MIN_PANEL_HEIGHT, float(report.panel_maximum_height))
		_check(int(presenter.get("_layout_token")) == settled_token
			and panel_node.get_global_rect() == panel
			and is_equal_approx(panel.size.y, intrinsic_height),
			"caption remeasurement converges to the actual child minimum without a perpetual layout loop")
		var header_valid := (header.vertical == narrow
			and str(report.rendered_speaker) == "SOURCE · %s" % snapshot.caption.speaker
			and str(report.rendered_text) == "[ hostile craft destroyed ]"
			and not bool(report.text_clipped)
			and panel.encloses(category) and panel.encloses(source)
			and (source.position.y >= category.end.y if narrow else (source.position.y < category.end.y and category.position.y < source.end.y)))
		if not header_valid or (narrow and (panel.position.y < 394.0 or panel.end.y > 564.0)):
			var source_label := presenter.get_node("%SpeakerLabel") as Label
			var stack := presenter.get_node("%CaptionStack") as VBoxContainer
			print("CAPTION_HEADER_FAILURE: band=%.0f vertical=%s header_valid=%s panel=%s header=%s header_min=%s stack=%s stack_min=%s category=%s source=%s source_min=%s source_lines=%d source_visible_lines=%d source_flags=%d body=%s body_lines=%d body_content=%.1f clipped=%s" % [
				band_width, str(header.vertical), str(header_valid), str(panel),
				str(header.get_global_rect()), str(header.get_combined_minimum_size()),
				str(stack.get_global_rect()), str(stack.get_combined_minimum_size()),
				str(category), str(source), str(source_label.get_combined_minimum_size()),
				source_label.get_line_count(), source_label.get_visible_line_count(),
				source_label.size_flags_horizontal, str(report.text_rect),
				int(report.text_line_count), float(report.text_content_height), str(report.text_clipped),
			])
		_check(header.vertical == narrow
			and (presenter.get_node("%Divider") as Control).visible == (not narrow)
			and str(report.rendered_speaker) == "SOURCE · %s" % snapshot.caption.speaker
			and str(report.rendered_text) == "[ hostile craft destroyed ]"
			and not bool(report.text_clipped)
			and panel.encloses(category) and panel.encloses(source)
			and (source.position.y >= category.end.y if narrow else (source.position.y < category.end.y and category.position.y < source.end.y)),
			"caption header reflows narrow/wide/narrow without dropping source, markers or body")
		if narrow:
			_check(panel.position.y >= 394.0 and panel.end.y <= 564.0,
				"the minimum HUD band's full source clears the measured reticle and interaction rows")
	presenter.clear_host_bottom_safe_margin()
	presenter.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await _settle()


func _test_reentry_requires_current_caption(viewport: SubViewport) -> void:
	var retained := PRESENTER_SCENE.instantiate() as CaptionPresenter
	viewport.add_child(retained)
	await _settle()
	var service := CaptionPresentationService.new()
	service.enqueue(CaptionPresentationEvent.new(
		&"radio.reentry-first", CaptionPresentationEvent.Category.RADIO,
		"Departed controller", "Clear the corridor.", 1.0, 70
	))
	service.enqueue(CaptionPresentationEvent.new(
		&"radio.reentry-next", CaptionPresentationEvent.Category.RADIO,
		"Current controller", "Corridor is clear.", 2.0, 70
	))
	retained.apply_presentation_snapshot(service.get_presentation_snapshot())
	await _settle()
	_check(retained.visible, "live first cue is visible before detaching the retained presenter")
	viewport.remove_child(retained)
	service.set_presentation_flags(false, false)
	service.advance_physics(1.0)
	_check(
		not retained.apply_presentation_snapshot(service.get_presentation_snapshot()),
		"disabled caption updates reject while the presenter is detached"
	)
	viewport.add_child(retained)
	await _settle()
	_check(
		not retained.visible and not bool(retained.get_layout_report().visible),
		"re-entry cannot flash an expired speaker before the caller refreshes disabled captions"
	)
	retained.apply_presentation_snapshot(service.get_presentation_snapshot())
	service.set_presentation_flags(true, false)
	retained.apply_presentation_snapshot(service.get_presentation_snapshot())
	await _settle()
	var promoted := retained.get_layout_report()
	_check(
		retained.visible
		and str(promoted.rendered_speaker) == "SOURCE · Current controller"
		and str(promoted.rendered_text) == "Corridor is clear.",
		"fresh enabled snapshot presents the queued cue with its current speaker"
	)
	viewport.remove_child(retained)
	service.advance_physics(2.0)
	viewport.add_child(retained)
	await _settle()
	_check(not retained.visible, "re-entry stays hidden when the last cue expired off-tree")
	retained.apply_presentation_snapshot(service.get_presentation_snapshot())
	await _settle()
	var expired := retained.get_layout_report()
	_check(
		not retained.visible
		and str(expired.rendered_speaker).is_empty()
		and str(expired.rendered_text).is_empty(),
		"fresh idle snapshot clears the expired retained speaker and body"
	)
	retained.queue_free()
	await process_frame


func _test_detached_layout_currentness(viewport: SubViewport, presenter: CaptionPresenter) -> void:
	presenter.set_ui_scale(1.0)
	presenter.apply_presentation_snapshot(_snapshot(false, "Retained layout baseline."))
	await _settle()
	var baseline := presenter.get_layout_report()
	presenter.set_ui_scale(1.5)
	viewport.remove_child(presenter)
	await process_frame
	await process_frame
	var detached := presenter.get_layout_report()
	var detached_snapshot := presenter.get_applied_snapshot()
	var detached_scale := presenter.get_ui_scale()
	var detached_apply := presenter.apply_presentation_snapshot(_snapshot(false, "Detached mutation."))
	var detached_scale_result := presenter.set_ui_scale(0.8)
	var detached_margin_result := presenter.set_host_bottom_safe_margin(288.0)
	presenter.clear_host_bottom_safe_margin()
	var detached_after_mutation := presenter.get_layout_report()
	_check(
		not presenter.is_inside_tree()
		and (detached.panel_rect as Rect2).is_equal_approx(baseline.panel_rect as Rect2),
		"detached deferred layout leaves the retained panel geometry unchanged"
	)
	_check(
		not detached_apply
		and not detached_scale_result
		and not detached_margin_result
		and presenter.get_applied_snapshot() == detached_snapshot
		and is_equal_approx(presenter.get_ui_scale(), detached_scale)
		and detached_after_mutation == detached,
		"detached presenter rejects public snapshot and layout mutation atomically"
	)
	viewport.add_child(presenter)
	await _settle()
	var reentry_snapshot := _snapshot(false, "Fresh re-entry snapshot.")
	presenter.set_ui_scale(1.25)
	presenter.set_host_bottom_safe_margin(188.0)
	var reentry_accepted := presenter.apply_presentation_snapshot(reentry_snapshot)
	await _settle()
	var reentered := presenter.get_layout_report()
	_check(
		presenter.is_inside_tree()
		and reentry_accepted
		and is_equal_approx(float(reentered.ui_scale), 1.25)
		and is_equal_approx(float(reentered.effective_safe_margin_bottom), 188.0)
		and str(reentered.rendered_text) == "Fresh re-entry snapshot."
		and not (reentered.panel_rect as Rect2).is_equal_approx(baseline.panel_rect as Rect2),
		"re-entry accepts fresh live snapshot and layout mutations"
	)


func _test_queued_layout_currentness(viewport: SubViewport) -> void:
	var queued := PRESENTER_SCENE.instantiate() as CaptionPresenter
	viewport.add_child(queued)
	await _settle()
	queued.set_ui_scale(1.5)
	queued.apply_presentation_snapshot(_snapshot(false, "Queued baseline."))
	await _settle()
	var token := int(queued.get("_layout_token"))
	var before := queued.get_layout_report()
	var before_snapshot := queued.get_applied_snapshot()
	var before_scale := queued.get_ui_scale()
	var before_margin := float(before.effective_safe_margin_bottom)
	queued.queue_free()
	var queued_apply := queued.apply_presentation_snapshot(_snapshot(false, "Queued mutation."))
	var queued_scale := queued.set_ui_scale(0.8)
	var queued_margin := queued.set_host_bottom_safe_margin(288.0)
	queued.clear_host_bottom_safe_margin()
	queued.call("_layout_pass_one", token)
	queued.call("_layout_pass_two", token)
	var after := queued.get_layout_report()
	_check(
		queued.is_inside_tree()
		and queued.is_queued_for_deletion()
		and not queued_apply
		and not queued_scale
		and not queued_margin
		and queued.get_applied_snapshot() == before_snapshot
		and is_equal_approx(queued.get_ui_scale(), before_scale)
		and is_equal_approx(float(after.effective_safe_margin_bottom), before_margin)
		and (after.panel_rect as Rect2).is_equal_approx(before.panel_rect as Rect2),
		"queued-but-live presenter rejects public and pending layout mutation atomically"
	)
	await process_frame


func _test_hidden_and_reduced_flash(presenter: CaptionPresenter) -> void:
	presenter.set_ui_scale(1.0)
	presenter.apply_presentation_snapshot(_snapshot(false, "Standard immediate presentation."))
	await _settle()
	var standard := presenter.get_layout_report()
	presenter.apply_presentation_snapshot(_snapshot(true, "Reduced-flash steady presentation."))
	await _settle()
	var reduced := presenter.get_layout_report()
	_check(
		standard.transition_policy == &"consumer_standard"
		and reduced.transition_policy == &"steady_no_flash"
		and int(reduced.animation_player_count) == 0
		and int(reduced.owned_tween_count) == 0
		and int(reduced.tween_count) == 0
		and presenter.modulate == Color.WHITE
		and presenter.self_modulate == Color.WHITE,
		"reduced-flash snapshots commit a steady full-opacity presentation with no animation owner"
	)
	var hidden := _hidden_snapshot(true)
	_check(presenter.apply_presentation_snapshot(hidden), "hidden service snapshot is accepted")
	await _settle()
	var hidden_report := presenter.get_layout_report()
	_check(
		not presenter.visible
		and not bool(hidden_report.visible)
		and bool(hidden_report.input_transparent)
		and str(hidden_report.rendered_category).is_empty()
		and str(hidden_report.rendered_speaker).is_empty()
		and str(hidden_report.rendered_text).is_empty(),
		"hidden snapshots are invisible, stale-text-free and input-transparent"
	)


func _test_authority_audit(presenter: CaptionPresenter) -> void:
	var first := presenter.audit()
	var second := presenter.audit()
	_check(
		bool(first.valid)
		and first == second
		and first.snapshot_input == &"caption_presentation_service_presentation_dictionary_only"
		and first.reduced_flash_policy == &"steady_no_animation"
		and not bool(first.audio_authority)
		and not bool(first.gameplay_authority)
		and not bool(first.activity_authority)
		and not bool(first.reward_authority)
		and not bool(first.ship_authority)
		and not bool(first.berth_authority),
		"deterministic audit grants only reusable caption presentation authority"
	)
	(first.layout_contract as Dictionary)["base_maximum_panel_width"] = -1.0
	_check(float(presenter.audit().layout_contract.base_maximum_panel_width) == 960.0, "audit dictionaries are deeply detached")


func _snapshot(reduced_flash: bool, text: String) -> Dictionary:
	return {
		"schema_version": 1,
		"service_id": &"caption-presentation-service",
		"generation": 3,
		"revision": 9,
		"visible": true,
		"captions_enabled": true,
		"reduced_flash": reduced_flash,
		"transition_policy": &"steady_no_flash" if reduced_flash else &"consumer_standard",
		"caption": {
			"stable_id": &"radio.layout-proof",
			"category": CaptionPresentationEvent.Category.RADIO,
			"category_id": &"radio",
			"speaker": "Mudds Controller",
			"text": text,
			"duration_physics_seconds": 12.0,
			"remaining_physics_seconds": 8.5,
			"priority": 70,
			"sequence": 4,
		},
	}.duplicate(true)


func _hidden_snapshot(reduced_flash: bool) -> Dictionary:
	return {
		"schema_version": 1,
		"service_id": &"caption-presentation-service",
		"generation": 3,
		"revision": 10,
		"visible": false,
		"captions_enabled": false,
		"reduced_flash": reduced_flash,
		"transition_policy": &"steady_no_flash" if reduced_flash else &"consumer_standard",
		"caption": {},
	}


func _semantic_snapshot(
		category_id: StringName,
		speaker: String,
		stable_id: StringName,
		priority: int,
		remaining: float
	) -> Dictionary:
	var snapshot := _snapshot(false, "Concurrent semantic cue.")
	var category := CaptionPresentationEvent.CATEGORY_IDS.find(category_id)
	(snapshot.caption as Dictionary)["stable_id"] = stable_id
	(snapshot.caption as Dictionary)["category"] = category
	(snapshot.caption as Dictionary)["category_id"] = category_id
	(snapshot.caption as Dictionary)["speaker"] = speaker
	(snapshot.caption as Dictionary)["priority"] = priority
	(snapshot.caption as Dictionary)["remaining_physics_seconds"] = remaining
	return snapshot


func _maximum_text() -> String:
	var seed := "WIDE CAPTION ROUTE STATUS — maintain corridor separation while traffic clears the fabrication annex. "
	var result := ""
	while result.length() < CaptionPresentationEvent.MAX_TEXT_LENGTH:
		result += seed
	return result.substr(0, CaptionPresentationEvent.MAX_TEXT_LENGTH)


func _settle() -> void:
	for _frame in 5:
		await process_frame


func _contrast_ratio(first: Color, second: Color) -> float:
	var a := _relative_luminance(first)
	var b := _relative_luminance(second)
	return (maxf(a, b) + 0.05) / (minf(a, b) + 0.05)


func _relative_luminance(color: Color) -> float:
	var linear := color.srgb_to_linear()
	return 0.2126 * linear.r + 0.7152 * linear.g + 0.0722 * linear.b


func _check(condition: bool, message: String) -> void:
	_assertions += 1
	if condition:
		print("PASS: ", message)
	else:
		_failures.append(message)
		push_error("FAIL: %s" % message)


func _finish() -> void:
	if _failures.is_empty():
		print("CAPTION_PRESENTER_LAYOUT_TEST_OK: %d assertions" % _assertions)
		quit(0)
		return
	printerr("CAPTION_PRESENTER_LAYOUT_TEST_FAILED: %s" % "; ".join(_failures))
	quit(1)
