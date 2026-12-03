# getting some useful batch files for processing R scripts and Rmarkdown files.
# Windows users only

#' @title Create batch files for processing R scripts and markdown files under Windows
#'
#' @description Convenience function for creating batch files that can be used under Windows to process R scripts, R markdown, and quarto  files. The main idea is that a user can click on the batch files within Windows Explorer to get the desired task done faster.
#'
#' @usage MakeBatch(file=NULL, static = FALSE)
#'
#'
#' MakeAdminBatch()
#'
#' @param file A character string for the file to be processed. The file need not yet exist. The extension must be one of Qmd, R, or Rmd.
#' @param static Should a fixed version of R be used? It will be the current version if set to TRUE or allowed to vary with new installations.
#'
#' @details These batch files are not for use in an R session. They do need to be created in an interactive session though. They are to provide users a means to process R scripts, quarto and Rmarkdown documents without needing to open an R session thereafter.
#'
#' If a file is specified, the function will create a single batch file that will process the file appropriately. Processing an R script will generate a Rout file, while an Rmd file is converted into HTML. Quarto files are tied to two batch files; one renders the document and should be used first, while the other is for the continuous previewing of the document in a browser.
#'
#' If no file is specified, the MakeBatch() function creates various files in the current working directory to show how the tools can be used.
#'
#' Files starting with the word test are for testing the batch files. An R script and an Rmarkdown file were created as well as the batch files that will process them into a Rout file and  an HTML document respectively. Pressing &lt;enter&gt; on these test*.bat files will process the test files appropriately.
#'
#' The other three batch files (ending in .bat) and any created using MakeAdminBatch() need to be moved to a folder on the user's path so that they can be called from anywhere. They could also be manually edited to suit the user's needs.
#'
#' The path.txt file shows the user what folders are already on the path list. The user can review this list and decide to alter the system variable if they so choose. The path.txt file has no value otherwise.
#'
#' @return NULL. The user is informed about the files that are created by way of message().
#'
#' @section Further instructions:
#' Once the RBatch.bat file has been moved to the desired folder that is included in the path for your system you can follow the steps below to get full value from this functionality.
#'
#' 1. Open windows explorer, and browse to the folder containing the test files.
#'
#' 2. Select the test.R script.
#'
#' 3. Under the File menu, look for the item Open with... (This might already be a submenu for some users; if so, the last item is Choose default program.)
#'
#' 4. We are going to choose to use a program on our computer. Do not go looking on the internet to see which program we need.
#'
#' 5. You may be able to write  a description of the file type. This is an R script but it may not yet be registered as such. Providing this detail is optional.
#'
#' 6. When given the chance to browse for the program to open the test.R script, browse to the folder where you placed Rbatch.bat and select it.
#'
#' 7. When you select OK, the test.R script will be processed by RBatch.bat and a new file test.Rout will be created.
#'
#' 8. Open test.Rout in any text editor you like. This file has the appearance of an R session window except for some processing time detail at the end. You will be able to read the commands that were originally in test.R as well as the output from these commands.
#'
#' @author A. Jonathan R. Godfrey with testing by JooYoung Seo
#'
#' @name MakeBatch
#' @aliases MakeAdminBatch
#' @export
MakeBatch <-
  function(file = NULL, static = FALSE) {
    if (interactive()) {
      if (.Platform$OS.type == "windows") {
        RHome <- .Ifelse(
          static,
          paste0('"', gsub("/", "\\\\", R.home())),
          paste0(.FindRInstallPathText, '"%InstallPath%')
        )
        if (is.null(file)) {
          # write a batch file for processing R scripts
          cat(
            paste0(RHome, '\\bin\\R.exe" CMD BATCH --vanilla --quiet %1\n'),
            file = "RBatch.bat"
          )
          .NewFile(file = "RBatch.bat")
          # write a batch file for processing a specific R markdown file
          cat(
            paste0(
              RHome,
              '\\bin\\RScript.exe" --vanilla -e \"rmarkdown::render(\'%1\')\"\n'
            ),
            file = "RmdBatch.bat"
          )
          .NewFile(file = "RmdBatch.bat")
          # write a batch file for processing all R markdown files
          cat(
            paste0(
              RHome,
              '\\bin\\Rscript.exe" --vanilla -e "BrailleR::ProcessAllRmd()"\n'
            ),
            file = "ProcessAllRmd.bat"
          )
          .NewFile(file = "ProcessAllRmd.bat")
          # write a batch file for processing all markdown files
          cat(
            paste0(
              RHome,
              '\\bin\\Rscript.exec" --vanilla -e "BrailleR::ProcessAllMd()"\n'
            ),
            file = "ProcessAllMd.bat"
          )
          .NewFile(file = "ProcessAllMd.bat")

          .MoveOntoPath()

          # write a file to show the system path settings
          cat(Sys.getenv("PATH"), file = "path.txt")
          .SavedInPath()
          # write a test Rmd file
          cat(
            "# a test file
## created by the BrailleR package

My R version is `r getRversion()` and is being used to create this test file
It will then be used to process the test file later once the necessary actions are taken in Windows Explorer.  \n",
            file = "test1.Rmd"
          )
          .NewFile(file = "test1.Rmd")
          MakeBatch("test1.Rmd")
          # write a test R script
          cat(
            "# a test file
## created by the BrailleR package

MySample=sample(100, 10)
MySample
mean(MySample)  \n",
            file = "test2.R"
          )
          cat("test2.R created successfully.\n")
          MakeBatch("test2.R")
          .ConsultHelpPage()
        } else {
          if (!file.exists(file)) {
            .FileDoesNotExist(file)
          }

          FullFile <- unlist(strsplit(file, split = ".", fixed = TRUE))
          if (endsWith(file, ".R") || endsWith(file, ".r")) {
            # write a batch file for processing the R script
            cat(
              paste0(
                RHome,
                '\\bin\\R.exe" CMD BATCH --vanilla --quiet ',
                FullFile[1],
                '.R\n'
              ),
              file = paste0(FullFile[1], ".bat")
            )
            .NewFile(file = paste0(FullFile[1], ".bat"))
          }
          if (endsWith(file, ".Qmd") || endsWith(file, ".qmd")) {
            # write batch files for rendering and previewing the quarto file
            cat(
              paste0('quarto preview "', file, '"'),
              file = paste0(FullFile[1], "Preview.bat")
            )
            .NewFile(file = paste0(FullFile[1], "Preview.bat"))
            cat(
              paste0('quarto render "', file, '"'),
              file = paste0(FullFile[1], ".bat")
            )
            .NewFile(file = paste0(FullFile[1], "Render.bat"))
          }
          if (endsWith(file, ".Rmd") || endsWith(file, ".rmd")) {
            # write a batch file for processing the R markdown file
            cat(
              paste0(
                RHome,
                '\\bin\\RScript.exe" -e "rmarkdown::render(\'',
                FullFile[1],
                '.Rmd\')"\n'
              ),
              file = paste0(FullFile[1], ".bat")
            )
            .NewFile(file = paste0(FullFile[1], ".bat"))
          }
        }
      } else {
        .WindowsOnly()
      }
    } else {
      .InteractiveOnly()
    }
    return(invisible(NULL))
  }
