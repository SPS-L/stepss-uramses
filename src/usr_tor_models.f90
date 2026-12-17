!> @file
!> @brief Dispatch table mapping torque/governor model names to procedure pointers
!! @details Contains the assoc_torque_ptr subroutine, which resolves a governor or
!!          mechanical-torque model name to the corresponding procedure pointer.
!!          Built-in models include the IEEE PES-TR1 governors (TGOV1, IEESGO,
!!          IEEEG1, IEEEG1_LCFB1, GAST, GGOV1, CIGRE_GT, GT1, CIGRE_CCPP, HYGOV, and the hydro governors
!!          HGOV_MH, HGOV_PID, HGOV_DD, HGOV_LL and HGOV_PID_KAPLAN) and the DEGOV1 diesel
!!          governor.  The prefix "tor_" is added automatically
!!          when absent.

!> @brief Map a torque/governor model name to its procedure pointer
!! @details Prepends "tor_" to modelname if not already present, then resolves it
!!          against the built-in select-case table.
!> @param[inout] modelname  Model name string (may be modified to add "tor_" prefix)
!> @param[out]   tor_ptr    On exit, points to the torque subroutine for the named model
subroutine assoc_torque_ptr(modelname,tor_ptr)

   use MODELING

   implicit none

   character(len=20), intent(inout):: modelname    !< model name; "tor_" prefix added if absent
   character(len=24):: modelname4                  !< internal name with guaranteed "tor_" prefix
   procedure(torque), pointer, intent(out) :: tor_ptr  !< procedure pointer set to the matched torque model
   external :: tor_DEGOV1
   external :: tor_HYGOV, tor_GAST, tor_TGOV1, tor_IEEEG1
   external :: tor_IEESGO, tor_IEEEG1_LCFB1, tor_GGOV1, tor_CIGRE_GT, tor_GT1, tor_CIGRE_CCPP
   external :: tor_HGOV_MH, tor_HGOV_PID, tor_HGOV_DD, tor_HGOV_LL, tor_HGOV_PID_KAPLAN
   !<<STEPSS-GUI:EXTERNALS>>

   if(modelname(1:4)=='tor_')then
      modelname4=modelname
   else
      modelname4='tor_'//modelname
   endif

   select case (modelname4)

   case('tor_HYGOV')
         tor_ptr=>tor_HYGOV
   case('tor_GAST')
         tor_ptr=>tor_GAST
   case('tor_TGOV1')
         tor_ptr=>tor_TGOV1
   case('tor_IEEEG1')
         tor_ptr=>tor_IEEEG1
   case('tor_IEESGO')
         tor_ptr=>tor_IEESGO
   case('tor_IEEEG1_LCFB1')
         tor_ptr=>tor_IEEEG1_LCFB1
   case('tor_GGOV1')
         tor_ptr=>tor_GGOV1
   case('tor_CIGRE_GT')
         tor_ptr=>tor_CIGRE_GT
   case('tor_GT1')
         tor_ptr=>tor_GT1
   case('tor_CIGRE_CCPP')
         tor_ptr=>tor_CIGRE_CCPP
   case('tor_HGOV_MH')
         tor_ptr=>tor_HGOV_MH
   case('tor_HGOV_PID')
         tor_ptr=>tor_HGOV_PID
   case('tor_HGOV_DD')
         tor_ptr=>tor_HGOV_DD
   case('tor_HGOV_LL')
         tor_ptr=>tor_HGOV_LL
   case('tor_HGOV_PID_KAPLAN')
         tor_ptr=>tor_HGOV_PID_KAPLAN
   case('tor_DEGOV1')
         tor_ptr=>tor_DEGOV1
   !case('tor_HQRVM')
   !      tor_ptr=>tor_HQRVM
   !case('tor_HQRVN')
   !      tor_ptr=>tor_HQRVN
   !case('tor_HQRVC')
   !      tor_ptr=>tor_HQRVC
   !case('tor_HQRVW')
   !      tor_ptr=>tor_HQRVW


   !<<STEPSS-GUI:CASES>>
   end select

end subroutine assoc_torque_ptr
