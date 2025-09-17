import QtQuick 2.4
import Lomiri.Components 1.3
import Lomiri.Components.Popups 1.3
import Lomiri.Components.Pickers 1.3
import Lomiri.Layouts 1.0

import U1db 1.0 as U1db

/* replace the 'incomplete' QML API U1db with the low-level QtQuick API */
import QtQuick.LocalStorage 2.0
import Lomiri.Components.ListItems 1.3 as ListItem

/* note: alias name must have first letter in upperCase */
import "../../js/utility.js" as Utility
import "../../js/storage.js" as Storage

/* import folder */
import "../../dialogs"

//---------------- Application Configuration ----------------
Page {
     id: configurationPage
     anchors.fill: parent
     visible: false

     header: PageHeader {
         title: i18n.tr("Application Configuration")
     }

     Column{
         id: appConfigurationTablet
         anchors.fill: parent
         spacing: units.gu(1.5)

         /* transparent placeholder */
         Rectangle {
             /* to get the background color of the curreunt theme. Necessary if default theme is not used */
             color: theme.palette.normal.background
             width: parent.width
             height: units.gu(6)
         }

         Component {
             id: operationResultDialogue
             OperationResult{}
         }

         /* Dialog to Ask a confirmation for a delete operation for meetings */
         Component{

               id: confirmDeleteDialogueComponent
               Dialog {
                   id: confirmDeleteDialogue
                   title: i18n.tr("Confirmation")
                   modal:true
                   text:i18n.tr("Remove meetings in the range (no restore) ?")

                   Label{
                       anchors.horizontalCenter: parent.horizontalCenter
                       id: deleteSuccessLabel
                       text: ""
                       color: LomiriColors.green
                   }

                   Button {
                      text: i18n.tr("Cancel")
                      onClicked: PopupUtils.close(confirmDeleteDialogue)
                   }

                   Button {
                       id: executeDeleteButton
                       text: i18n.tr("Execute")
                       onClicked: {

                           var meetingStatus = i18n.tr("SCHEDULED");

                           if (meetingTypeModel.get(meetingTypeItemSelector.selectedIndex).name === "<b>"+i18n.tr("Archived")+"</b>") {
                              meetingStatus = i18n.tr("ARCHIVED")
                           }

                           var deletedMeetings = Storage.deleteMeetingByStatusAndTime(dateFromButton.text,dateToButton.text,meetingStatus);

                           deleteSuccessLabel.text = i18n.tr("Done, deleted")+": "+deletedMeetings+" "+i18n.tr("meeting(s)")

                           executeDeleteButton.enabled = false;

                           /* update today meetings count */
                           Storage.getTodayMeetings();
                       }
                   }
               }
           }


           Row{
               id: maintenanceRowHeader
               anchors.horizontalCenter: parent.horizontalCenter
               Label{
                   text: "<b>"+i18n.tr("MAINTENANCE: delete old meetings")+"</b>"
               }
           }


           Row{
                  id: dateRow
                  anchors.horizontalCenter: parent.horizontalCenter
                  spacing: units.gu(1)

                  //------------------ Date from ------------------
                  /* Create a PopOver containing a DatePicker, necessary use a PopOver a container due to a bug on setting minimum date
                      with a simple DatePicker Component
                  */
                  Component {
                       id: popoverDateFromPickerComponent
                       Popover {
                           id: popoverDateFromPicker

                           DatePicker {
                               id: fromTimePicker
                               mode: "Days|Months|Years"
                               minimum: {
                                   var time = new Date()
                                   time.setFullYear('2000')
                                   return time
                               }
                               /* when Datepicker is closed, is updated the date shown in the button */
                               Component.onDestruction: {
                                   dateFromButton.text = Qt.formatDateTime(fromTimePicker.date, "dd MMMM yyyy")
                               }
                           }
                       }
                   }

                   /* open the popover component with DatePicker */
                   Button {
                       id: dateFromButton
                       text: i18n.tr("From")+"..." //Qt.formatDateTime(new Date(), "dd MMMM yyyy")
                       width: units.gu(18)
                       onClicked: {
                          PopupUtils.open(popoverDateFromPickerComponent, dateFromButton)
                       }
                   }
                }

                Row{
                   id: dateToRow
                   anchors.horizontalCenter: parent.horizontalCenter
                   spacing: units.gu(1)

                   //------------------ Date to ------------------

                   /* Create a PopOver containing a DatePicker, necessary use a PopOver a container due to a bug on setting minimum date
                      with a simple DatePicker Component
                   */
                   Component {
                       id: popoverDateToPickerComponent
                       Popover {
                           id: popoverDateToPicker

                           DatePicker {
                               id: toTimePicker
                               mode: "Days|Months|Years"

                               /* when Datepicker is closed, is updated the date shown in the button */
                               Component.onDestruction: {
                                   dateToButton.text = Qt.formatDateTime(toTimePicker.date, "dd MMMM yyyy")
                               }
                           }
                       }
                   }

                   /* open the popOver component with DatePicker */
                   Button {
                       id: dateToButton
                       text: i18n.tr("To")+"..." //Qt.formatDateTime(new Date(), "dd MMMM yyyy")
                       width: units.gu(18)
                       onClicked: {
                          PopupUtils.open(popoverDateToPickerComponent, dateToButton)
                       }
                   }
              }

              Row{
                  id: selectRow
                  anchors.horizontalCenter: parent.horizontalCenter
                  spacing: units.gu(1)

                   //----------- meeting status selector --------------
                   Component {
                         id: meetingTypeSelectorDelegate
                         OptionSelectorDelegate { text: name; subText: description; }
                   }

                   /* The meeting status shown in the combo box */
                   ListModel {
                         id: meetingTypeModel
                   }

                   /* fill listmodel using this method because allow you to use i18n */
                   Component.onCompleted: {
                       meetingTypeModel.append( { name: "<b>"+i18n.tr("Scheduled")+"</b>", description: i18n.tr("meetings to participate"), value:1 } );
                       meetingTypeModel.append( { name: "<b>"+i18n.tr("Archived")+"</b>", description: i18n.tr("participated old meetings"), value:2 } );
                   }

                   Label {
                       id: meetingStatusItemSelectorLabel
                       anchors.verticalCenter: meetingStatusContainer.verticalCenter
                       text: i18n.tr("Status")+":"
                   }

                   Rectangle{
                       id: meetingStatusContainer
                       width: appConfigurationTablet.width - meetingStatusItemSelectorLabel.width - units.gu(10)
                       height:units.gu(10)
                       /* to get the background color of the curreunt theme. Necessary if default theme is not used */
                       color: theme.palette.normal.background

                       ListItem.ItemSelector {
                           id: meetingTypeItemSelector
                           delegate: meetingTypeSelectorDelegate
                           model: meetingTypeModel
                           containerHeight: itemHeight * 3
                           expanded: true
                       }
                   }
              }

              Row{
                   anchors.horizontalCenter: parent.horizontalCenter

                   Button {
                       id: confirmDeleteButton
                       anchors.verticalCenter: dateToButton.verticalCenter
                       text:  i18n.tr("Delete")
                       iconName: "delete"
                       width: units.gu(18)
                       color: LomiriColors.red
                       onClicked: {
                          PopupUtils.open(confirmDeleteDialogueComponent, confirmDeleteButton)
                       }
                   }
               }
     }

}
