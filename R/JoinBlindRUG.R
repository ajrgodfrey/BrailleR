
#' @export
ThankYou =
    function() {
      if (interactive()) {
        create.post(
            address = "a.j.godfrey@massey.ac.nz",
            subject = "Thank you for BrailleR",
            instructions = "Hello Jonathan,\n\n",
            info = "Please let me know a little about yourself, where you are working or studying, and how you learned about BrailleR.\n")
      } else {
        .InteractiveOnly()
      }
      return(invisible(NULL))
    }

#' @title Send an email based on a template
#'
#' @description Template email messages have been created to help you send feedback to the package creator or to join the Blind R Users Group email list. The BlindRUG email list is a forum where we can discuss issues about using R as a blind person. List traffic is light. You can join and leave as you see fit.
#'
#' @usage JoinBlindRUG()
#'
#' ThankYou()
#'
#' @details You will get an email prepared in your selected email client. If you're wanting to join the BlindRUG list, just press send without editing that message at all. Pretty soon, the server will send you a message that you will need to reply to in order to finalise the subscription. Once you have joined the list you will be sent an initial welcome message.
#'
#'
#' If you are sending in feedback, then please do tell me how you heard about BrailleR and where you are studying or working.
#'
#' @return NULL. These functions are intended for their side effects.
#'
#' @author A. Jonathan R. Godfrey
#'
#' @name JoinBlindRUG
#' @aliases ThankYou
#' @export
JoinBlindRUG =
    function() {
      if (interactive()) {
        create.post(
            address = "BlindRUG-request@nfbnet.org", subject = "subscribe",
            instructions = "end",
            info = "Just send this message without altering it in any way; wait for an automated reply from the mail server. Just press reply to that message and send it back. You will be joined to BlindRUG very soon afterwards.\n")
      } else {
        .InteractiveOnly()
      }
      return(invisible(NULL))
    }
