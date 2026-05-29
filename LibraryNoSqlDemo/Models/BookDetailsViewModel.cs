namespace LibraryNoSqlDemo.Models
{
    public class BookDetailsViewModel
    {
        public Book Book { get; set; } = new Book();

        public List<Loan> Loans { get; set; } = new List<Loan>();

        public Loan NewLoan { get; set; } = new Loan();
    }
}