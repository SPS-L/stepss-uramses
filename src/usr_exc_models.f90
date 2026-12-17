!> @file
!> @brief Dispatch table mapping excitation controller model names to procedure pointers
!! @details Contains the assoc_exciter_ptr subroutine, which resolves a model-name
!!          string to the corresponding exciter procedure pointer through a
!!          select-case block covering the IEEE Std 421.5-2016 excitation systems
!!          compiled into RAMSES (DC1C to DC4C with DC3A, AC1C to AC11C, ST1C to ST10C).
!!          The prefix "exc_" is automatically prepended to the model name if not
!!          already present.

!> @brief Map an excitation controller model name to its procedure pointer
!! @details Prepends "exc_" to modelname if not already present, then resolves the
!!          resulting string against the built-in model select-case table.
!!          The caller must pass a valid procedure pointer variable; if the model
!!          name is not found the pointer is left unchanged and no error is raised.
!> @param[inout] modelname  Model name string (may be modified to add "exc_" prefix)
!> @param[inout] exc_ptr    On exit, points to the exciter subroutine for the named model
subroutine assoc_exciter_ptr(modelname,exc_ptr)

   use MODELING

   implicit none

   character(len=20), intent(inout):: modelname    !< model name; "exc_" prefix added if absent
   character(len=24):: modelname4                  !< internal name with guaranteed "exc_" prefix
   procedure(exciter), pointer, intent(inout) :: exc_ptr  !< procedure pointer set to the matched exciter
   external :: exc_DC3A
   external :: exc_ST1C, exc_AC1C, exc_AC4C, exc_AC8C, exc_ST2C
   external :: exc_DC1C, exc_DC2C, exc_DC4C, exc_AC2C, exc_AC3C, exc_AC5C, exc_AC6C
   external :: exc_AC7C
   external :: exc_AC9C
   external :: exc_AC10C
   external :: exc_AC11C
   external :: exc_ST3C
   external :: exc_ST4C
   external :: exc_ST5C
   external :: exc_ST6C
   external :: exc_ST7C
   external :: exc_ST8C
   external :: exc_ST9C
   external :: exc_ST10C
   ! Models built from custom_models/ in this repository. Declare your own
   ! here alongside the pre-compiled ones above.
   !<<STEPSS-GUI:EXTERNALS>>

   if(modelname(1:4)=='exc_')then
      modelname4=modelname
   else
      modelname4='exc_'//modelname
   endif


   select case (modelname4)
      case('exc_DC3A')
         exc_ptr=>exc_DC3A

      case('exc_ST1C')
         exc_ptr=>exc_ST1C
      case('exc_AC1C')
         exc_ptr=>exc_AC1C
      case('exc_AC4C')
         exc_ptr=>exc_AC4C
      case('exc_AC8C')
         exc_ptr=>exc_AC8C
      case('exc_ST2C')
         exc_ptr=>exc_ST2C
      case('exc_DC1C')
         exc_ptr=>exc_DC1C
      case('exc_DC2C')
         exc_ptr=>exc_DC2C
      case('exc_DC4C')
         exc_ptr=>exc_DC4C
      case('exc_AC2C')
         exc_ptr=>exc_AC2C
      case('exc_AC3C')
         exc_ptr=>exc_AC3C
      case('exc_AC5C')
         exc_ptr=>exc_AC5C
      case('exc_AC6C')
         exc_ptr=>exc_AC6C
      case('exc_AC7C')
         exc_ptr=>exc_AC7C
      case('exc_AC9C')
         exc_ptr=>exc_AC9C
      case('exc_AC10C')
         exc_ptr=>exc_AC10C
      case('exc_AC11C')
         exc_ptr=>exc_AC11C
      case('exc_ST3C')
         exc_ptr=>exc_ST3C
      case('exc_ST4C')
         exc_ptr=>exc_ST4C
      case('exc_ST5C')
         exc_ptr=>exc_ST5C
      case('exc_ST6C')
         exc_ptr=>exc_ST6C
      case('exc_ST7C')
         exc_ptr=>exc_ST7C
      case('exc_ST8C')
         exc_ptr=>exc_ST8C
      case('exc_ST9C')
         exc_ptr=>exc_ST9C
      case('exc_ST10C')
         exc_ptr=>exc_ST10C

      ! Models compiled from custom_models/ in this repository. Add your own
      ! below; the name is what a .dat file's EXC record refers to, with or
      ! without the "exc_" prefix.

      !<<STEPSS-GUI:CASES>>
      case default
   end select

end subroutine assoc_exciter_ptr

!> @brief Map a stabilizer or limiter model name to its procedure pointer
!! @details The slot name in lower case and an underscore are prepended to the model name
!!          (pss_, oel_, uel_ or scl_), and the result is resolved against the models compiled
!!          into RAMSES. The pointer is left unchanged when the name is not found.
!> @param[in]  slot       PSS, OEL, UEL or SCL
!> @param[in]  modelname  Model name as written in the record
!> @param[out] aux_ptr    On exit, points to the model subroutine
subroutine assoc_excaux_ptr(slot,modelname,aux_ptr)

   use MODELING

   implicit none

   character(len=3), intent(in):: slot
   character(len=20), intent(in):: modelname
   procedure(exciter), pointer, intent(inout) :: aux_ptr
   character(len=24):: fullname
   external :: pss_PSS1A
   external :: pss_PSS2C
   external :: pss_PSS3C
   external :: pss_PSS4C
   external :: pss_PSS5C
   external :: pss_PSS6C
   external :: pss_PSS7C
   external :: oel_OEL2C
   external :: oel_OEL3C
   external :: oel_OEL4C
   external :: scl_SCL1C
   external :: scl_SCL2C
   external :: uel_UEL1
   external :: uel_UEL2C
   ! Declare your own stabilizer and limiter models here, for example
   ! external :: pss_MYPSS

   select case (slot)
      case('PSS')
         fullname='pss_'//modelname
      case('OEL')
         fullname='oel_'//modelname
      case('UEL')
         fullname='uel_'//modelname
      case('SCL')
         fullname='scl_'//modelname
      case default
         return
   end select

   select case (fullname)
      case('pss_PSS1A')
         aux_ptr=>pss_PSS1A
      case('pss_PSS2C')
         aux_ptr=>pss_PSS2C
      case('pss_PSS3C')
         aux_ptr=>pss_PSS3C
      case('pss_PSS4C')
         aux_ptr=>pss_PSS4C
      case('pss_PSS5C')
         aux_ptr=>pss_PSS5C
      case('pss_PSS6C')
         aux_ptr=>pss_PSS6C
      case('pss_PSS7C')
         aux_ptr=>pss_PSS7C
      case('oel_OEL2C')
         aux_ptr=>oel_OEL2C
      case('oel_OEL3C')
         aux_ptr=>oel_OEL3C
      case('oel_OEL4C')
         aux_ptr=>oel_OEL4C
      case('scl_SCL1C')
         aux_ptr=>scl_SCL1C
      case('scl_SCL2C')
         aux_ptr=>scl_SCL2C
      case('uel_UEL1')
         aux_ptr=>uel_UEL1
      case('uel_UEL2C')
         aux_ptr=>uel_UEL2C
      ! case('pss_MYPSS')
      !    aux_ptr=>pss_MYPSS
      case default
   end select

end subroutine assoc_excaux_ptr
