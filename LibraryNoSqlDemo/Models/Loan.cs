namespace LibraryNoSqlDemo.Models
{
    public class Loan
    {
        public Guid LibroId { get; set; }

        public DateTime FechaPrestamo { get; set; }

        public string Estudiante { get; set; } = string.Empty;

        public string Estado { get; set; } = string.Empty;

        public string Notas { get; set; } = string.Empty;
    }
}