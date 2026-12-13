# Apply the Rev 1 mirror visibility hook after code generation, before compilation.
set(_mirror_file "${CMAKE_CURRENT_SOURCE_DIR}/generated/default/fm4_recomp.12.cpp")
file(READ "${_mirror_file}" _mirror_source)
set(_mirror_old [=[loc_8237D5B8:
	// clrlwi. r11,r3,24
	ctx.r11.u64 = ctx.r3.u32 & 0xFF;
	ctx.cr0.compare<int32_t>(ctx.r11.s32, 0, ctx.xer);
	// beq 0x8237d8fc
	if (ctx.cr0.eq) goto loc_8237D8FC;]=])
set(_mirror_new [=[loc_8237D5B8:
	// clrlwi. r11,r3,24
	ctx.r11.u64 = ctx.r3.u32 & 0xFF;
	ctx.cr0.compare<int32_t>(ctx.r11.s32, 0, ctx.xer);
	// beq 0x8237d8fc
	if (ctx.cr0.eq && !(Fm4CockpitVirtualMirrorEnabled() &&
	    REX_LOAD_U32(REX_LOAD_U32(ctx.r30.u32 + 12)) == 0x82004D0C)) goto loc_8237D8FC;]=])
string(FIND "${_mirror_source}" "${_mirror_new}" _mirror_done)
if(_mirror_done EQUAL -1)
    string(FIND "${_mirror_source}" "${_mirror_old}" _mirror_found)
    if(_mirror_found EQUAL -1)
        message(FATAL_ERROR "Cockpit mirror: unexpected generated code. Restore the original generated file or regenerate code before configuring.")
    endif()
    string(REPLACE "${_mirror_old}" "${_mirror_new}" _mirror_source "${_mirror_source}")
    file(WRITE "${_mirror_file}" "bool Fm4CockpitVirtualMirrorEnabled();\n${_mirror_source}")
endif()
