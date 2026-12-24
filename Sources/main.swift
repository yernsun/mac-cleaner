import Foundation

let arguments = Array(CommandLine.arguments.dropFirst())
if arguments.first?.hasPrefix("--") == true { exit(CLI.run(arguments)) }
#if !CONSOLE
TidyMeterApp.main()
#endif
